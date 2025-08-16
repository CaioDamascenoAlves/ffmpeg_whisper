#!/bin/bash

# Script de benchmark para whisper.cpp com diferentes modelos
set -e

echo "=== Benchmark Whisper.cpp ==="

MODELS_DIR="/workspace/models"
AUDIO_FILE="/workspace/audio/test_audio.wav"
OUTPUT_DIR="/workspace/output/benchmark"

mkdir -p "$OUTPUT_DIR"

# Lista de modelos para testar (adicione URLs conforme necessário)
declare -A MODELS
MODELS["tiny"]="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-tiny.bin"
# MODELS["base"]="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin"
# MODELS["small"]="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin"

# Função para baixar modelo se não existir
download_model() {
    local model_name="$1"
    local model_url="$2"
    local model_path="$MODELS_DIR/ggml-${model_name}.bin"
    
    if [ ! -f "$model_path" ]; then
        echo "Baixando modelo $model_name..."
        wget -O "$model_path" "$model_url"
    else
        echo "Modelo $model_name já existe"
    fi
}

# Função para executar benchmark
run_benchmark() {
    local model_name="$1"
    local model_path="$MODELS_DIR/ggml-${model_name}.bin"
    
    echo "Executando benchmark com modelo: $model_name"
    
    # Executar whisper e medir tempo
    time_output=$(TIMEFORMAT='%3R'; time (whisper -m "$model_path" -f "$AUDIO_FILE" -otxt -of "$OUTPUT_DIR/${model_name}") 2>&1)
    
    echo "Tempo para $model_name: $time_output"
    echo "$model_name: $time_output" >> "$OUTPUT_DIR/benchmark_results.txt"
}

# Criar arquivo de áudio de teste se não existir
if [ ! -f "$AUDIO_FILE" ]; then
    echo "Criando arquivo de áudio de teste..."
    ffmpeg -f lavfi -i "sine=frequency=440:duration=30" -ar 16000 -ac 1 "$AUDIO_FILE" -y
fi

# Executar benchmark para cada modelo
for model_name in "${!MODELS[@]}"; do
    download_model "$model_name" "${MODELS[$model_name]}"
    run_benchmark "$model_name"
    echo "----------------------------------------"
done

echo "=== Benchmark concluído ==="
echo "Resultados salvos em: $OUTPUT_DIR/benchmark_results.txt"