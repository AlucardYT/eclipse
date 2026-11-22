#include "beattracker.hpp"

#include "audiocollector.hpp"
#include "audioprovider.hpp"

namespace eclipse::services {

BeatProcessor::BeatProcessor(QObject* parent)
    : AudioProcessor(parent)
    , m_tempo(new_aubio_tempo("default", 1024, ac::k_chunkSize, ac::k_sampleRate))
    , m_in(new_fvec(ac::k_chunkSize))
    , m_out(new_fvec(2)) {};

BeatProcessor::~BeatProcessor() {
    if (m_tempo) {
        del_aubio_tempo(m_tempo);
    }
    if (m_in) {
        del_fvec(m_in);
    }
    if (m_out) {
        del_fvec(m_out);
    }
}

void BeatProcessor::process() {
    if (!m_tempo || !m_in) {
        return;
    }

    auto& collector = AudioCollector::instance();
    if (m_sincronizar) {
        m_cursor = collector.streamPosition();
        m_sincronizar = false;
    }

    // Consome tudo o que chegou, em ordem: o aubio precisa do sinal contínuo.
    // (Antes lia só a "foto" mais recente do buffer a cada ~11 ms, repetindo e
    // pulando pedaços — o andamento saía errado.)
    bool bateu = false;
    while (collector.readStream(m_in->data, ac::k_chunkSize, m_cursor) == ac::k_chunkSize) {
        aubio_tempo_do(m_tempo, m_in, m_out);
        if (!qFuzzyIsNull(m_out->data[0])) {
            bateu = true;
        }
    }
    if (bateu) {
        emit beat(aubio_tempo_get_bpm(m_tempo));
    }
}

BeatTracker::BeatTracker(QObject* parent)
    : AudioProvider(parent)
    , m_bpm(120) {
    m_processor = new BeatProcessor();
    init();

    // O sinal beat do tracker nunca era emitido: o gato só seguia o timer de
    // reserva, fora do tempo da música.
    connect(static_cast<BeatProcessor*>(m_processor), &BeatProcessor::beat, this, [this](smpl_t bpm) {
        updateBpm(bpm);
        emit beat(bpm);
    });
}

smpl_t BeatTracker::bpm() const {
    return m_bpm;
}

void BeatTracker::updateBpm(smpl_t bpm) {
    if (!qFuzzyCompare(bpm + 1.0f, m_bpm + 1.0f)) {
        m_bpm = bpm;
        emit bpmChanged();
    }
}

} // namespace eclipse::services
