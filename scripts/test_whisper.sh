#!/bin/bash

# Script para testar FFmpeg 8.0 com whisper.cpp
set -e

echo "=== Teste do FFmpeg 8.0 com Whisper.cpp ==="

# Verificar se FFmpeg foi compilado corretamente
echo "Verificando versão do FFmpeg..."
ffmpeg -version | head -1

# Verificar se whisper.cpp está disponível
echo "Verificando whisper.cpp..."
which whisper || echo "Whisper standalone não encontrado"

# Função para testar transcrição com FFmpeg
test_ffmpeg_whisper() {
    local input_file="$1"
    local output_file="$2"
    
    echo "Testando transcrição com FFmpeg + Whisper..."
    echo "Arquivo de entrada: $input_file"
    echo "Arquivo de saída: $output_file"
    
    # Usar FFmpeg com filtro whisper (se disponível)
    ffmpeg -i "$input_file" -af "whisper=model=/workspace/models/ggml-base.bin" -f null - 2>&1 | tee "$output_file"
}

# Função para testar whisper.cpp standalone
test_whisper_standalone() {
    local input_file="$1"
    local output_file="$2"
    
    echo "Testando whisper.cpp standalone..."
    
    # Converter para WAV se necessário (whisper.cpp funciona melhor com WAV)
    local wav_file="/tmp/audio.wav"
    
    # Verificar se é OGG e converter
    if [[ "$input_file" == *.ogg ]]; then
        echo "Convertendo OGG para WAV..."
        ffmpeg -i "$input_file" -ar 16000 -ac 1 -c:a pcm_s16le "$wav_file" -y
        input_file="$wav_file"
    fi
    
    # Executar whisper com detecção automática de idioma
    echo "Transcrevendo com detecção automática de idioma..."
    whisper -m /workspace/models/ggml-base.bin -f "$input_file" -l auto -otxt -of "$output_file"
}

# Verificar se há arquivos de áudio para teste
if [ -z "$(ls -A /workspace/audio 2>/dev/null)" ]; then
    echo "Nenhum arquivo de áudio encontrado em /workspace/audio"
    echo "Criando um arquivo de teste..."
    
    # Gerar um arquivo de áudio de teste
    ffmpeg -f lavfi -i "sine=frequency=1000:duration=5" -ar 16000 /workspace/audio/test_tone.wav -y
    echo "Arquivo de teste criado: /workspace/audio/test_tone.wav"
fi

# Testar cada arquivo de áudio encontrado
for audio_file in /workspace/audio/*; do
    if [ -f "$audio_file" ]; then
        filename=$(basename "$audio_file")
        echo "Processando: $filename"
        
        # Testar whisper.cpp standalone
        output_file="/workspace/output/${filename%.*}_whisper.txt"
        test_whisper_standalone "$audio_file" "$output_file"
        
        echo "Resultado salvo em: $output_file"
        echo "----------------------------------------"
    fi
done

echo "=== Teste concluído ==="