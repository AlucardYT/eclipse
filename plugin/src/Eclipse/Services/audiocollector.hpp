#pragma once

#include <qmutex.h>
#include <qqmlintegration.h>

#include <pipewire/pipewire.h>
#include <spa/param/audio/format-utils.h>

#include <atomic>
#include <stop_token>
#include <thread>
#include <vector>

#include "service.hpp"

namespace eclipse::services {

namespace ac {

constexpr quint32 k_sampleRate = 44100;
constexpr quint32 k_chunkSize = 512;

} // namespace ac

class AudioCollector;

class PipeWireWorker {
public:
    explicit PipeWireWorker(std::stop_token token, AudioCollector* collector);

    void run();

private:
    pw_main_loop* m_loop;
    pw_stream* m_stream;
    spa_source* m_timer;
    bool m_idle;

    std::stop_token m_token;
    AudioCollector* m_collector;

    static void handleTimeout(void* data, uint64_t expirations);
    void streamStateChanged(pw_stream_state state);
    void processStream();

    [[nodiscard]] static unsigned int nextPowerOf2(unsigned int n);
};

class AudioCollector : public Service {
    Q_OBJECT

public:
    AudioCollector(const AudioCollector&) = delete;
    AudioCollector& operator=(const AudioCollector&) = delete;

    static AudioCollector& instance();

    void clearBuffer();
    void loadChunk(const qint16* samples, quint32 count);
    quint32 readChunk(float* out, quint32 count = 0);
    quint32 readChunk(double* out, quint32 count = 0);

    // Fluxo contínuo (sem perder nem repetir amostras), para quem precisa do
    // áudio inteiro em ordem, como o BeatTracker. Cada leitor guarda o seu cursor.
    [[nodiscard]] quint64 streamPosition() const;
    quint32 readStream(float* out, quint32 count, quint64& cursor);

private:
    explicit AudioCollector(QObject* parent = nullptr);
    ~AudioCollector() override;

    std::jthread m_thread;
    std::vector<float> m_buffer1;
    std::vector<float> m_buffer2;
    std::atomic<std::vector<float>*> m_readBuffer;
    std::atomic<std::vector<float>*> m_writeBuffer;
    static constexpr quint32 k_ringSize = 1u << 15; // ~0,74 s a 44,1 kHz
    std::vector<float> m_ring;
    std::atomic<quint64> m_ringWrite;
    quint32 m_sampleCount;

    [[nodiscard]] std::vector<float>* claimWriteBuffer();
    void publishWriteBuffer(std::vector<float>* writeBuffer);

    void reload();
    void start() override;
    void stop() override;
};

} // namespace eclipse::services
