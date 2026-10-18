pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import qs.utils

Singleton {
    id: root

    // konachan.net is the safe-only mirror of konachan.com
    readonly property string apiBase: "https://konachan.net"
    readonly property int pageSize: 40

    // Search state
    property bool loading: false
    property string lastQuery: ""
    property bool lastRandom: false
    property int currentPage: 1
    property int lastPage: 1
    property list<var> results
    property var currentWallpaper: null

    signal searchComplete(var results, var meta)
    signal downloadProgress(string id, real progress)
    signal downloadComplete(string id, string path)
    signal downloadFailed(string id, string error)

    // Words typed by the user are Konachan tags (multi-word tags use underscores)
    function buildUrl(query: string, random: bool, page: int): string {
        let tags = query.trim().split(/\s+/).filter(t => t).join(" ");
        tags += " rating:safe";
        if (random)
            tags += " order:random";
        return `${apiBase}/post.json?limit=${pageSize}&page=${page}&tags=${encodeURIComponent(tags)}`;
    }

    // Normalise posts to the shape the UI expects (id, path, thumbs, resolution)
    function normalise(post: var): var {
        return {
            id: post.id.toString(),
            path: post.file_url,
            sample: post.sample_url || post.jpeg_url || post.file_url,
            ext: post.file_ext || "",
            thumbs: {
                large: post.preview_url,
                small: post.preview_url
            },
            resolution: `${post.width}x${post.height}`
        };
    }

    function fetch(query: string, random: bool, page: int): void {
        if (!query || query.trim() === "")
            return;

        loading = true;
        lastQuery = query;
        lastRandom = random;
        currentPage = page;

        const url = buildUrl(query, random, page);
        console.log("Konachan search:", url);

        Requests.get(url, text => {
            try {
                const json = JSON.parse(text);
                results = (Array.isArray(json) ? json : []).filter(p => p.file_url).map(normalise);
                // The JSON API has no total count: a full page means there may be more
                lastPage = results.length >= pageSize ? currentPage + 1 : currentPage;
                loading = false;
                searchComplete(results, {});
            } catch (e) {
                loading = false;
                console.error("Konachan parse error:", e);
                searchComplete([], {});
            }
        });
    }

    function search(query: string, page: int): void {
        fetch(query, false, page && page > 0 ? page : 1);
    }

    function searchRandom(query: string): void {
        fetch(query, true, 1);
    }

    function searchNextPage(): void {
        if (currentPage < lastPage && lastQuery)
            fetch(lastQuery, lastRandom, currentPage + 1);
    }

    function downloadWallpaper(wallpaper: var): void {
        if (!wallpaper || !wallpaper.path) {
            console.error("Konachan: Invalid wallpaper data");
            return;
        }

        let ext = (wallpaper.ext || (wallpaper.path.match(/\.([a-zA-Z]{3,4})(?:\?|$)/) || [])[1] || "jpg").toLowerCase();
        if (ext === "jpeg")
            ext = "jpg";

        const tmpPath = `${Paths.cache}/konachan-${wallpaper.id}.tmp`;
        const dstPath = `${Paths.wallsdir}/konachan-${wallpaper.id}.${ext}`;

        currentWallpaper = {
            id: wallpaper.id,
            ext: ext
        };
        downloadProc.wallpaperId = wallpaper.id;
        downloadProc.tmpPath = tmpPath;
        downloadProc.dstPath = dstPath;

        console.log("Konachan: Downloading", wallpaper.path, "to", dstPath);

        downloadProc.command = ["curl", "-L", "-s", "-f", "-o", tmpPath, wallpaper.path];
        downloadProc.running = true;
    }

    IpcHandler {
        function doSearch(query: string): void {
            search(query, 1);
        }

        function doRandom(query: string): void {
            searchRandom(query);
        }

        target: "konachan"
    }

    Process {
        id: downloadProc

        property string wallpaperId: ""
        property string tmpPath: ""
        property string dstPath: ""

        // qmllint disable signal-handler-parameters
        onExited: code => {
            if (code !== 0) {
                downloadFailed(wallpaperId, "Download failed: " + code);
                return;
            }
            if (currentWallpaper) {
                moveProc.command = ["mv", "-f", downloadProc.tmpPath, downloadProc.dstPath];
                moveProc.running = true;
            }
            currentWallpaper = null;
        }
    }

    Process {
        id: moveProc

        // qmllint disable signal-handler-parameters
        onExited: code => {
            if (code !== 0) {
                downloadFailed(downloadProc.wallpaperId, "Failed to save wallpaper (exit " + code + ")");
                return;
            }
            sortProc.command = [root.sortScript, "--arquivo", downloadProc.dstPath, Paths.wallsdir];
            sortProc.running = true;
        }
    }

    // Moves the wallpaper into its colour folder (Red, Blue, pink...) and prints the final path
    readonly property string sortScript: `${Quickshell.env("HOME")}/.local/bin/organizar-wallpapers`

    Process {
        id: sortProc

        stdout: StdioCollector {
            id: sortOut
        }

        // qmllint disable signal-handler-parameters
        onExited: code => {
            const path = sortOut.text.trim();
            downloadComplete(downloadProc.wallpaperId, code === 0 && path ? path : downloadProc.dstPath);
        }
    }
}
