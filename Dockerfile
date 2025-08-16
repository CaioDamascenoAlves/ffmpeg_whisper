FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    pkg-config \
    yasm \
    nasm \
    libx264-dev \
    libx265-dev \
    libmp3lame-dev \
    libopus-dev \
    libvorbis-dev \
    libvpx-dev \
    libfdk-aac-dev \
    libass-dev \
    libfreetype6-dev \
    libgnutls28-dev \
    libsdl2-dev \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Build whisper.cpp
WORKDIR /tmp
RUN git clone https://github.com/ggerganov/whisper.cpp.git && \
    cd whisper.cpp && \
    make -j$(nproc) && \
    cp build/bin/whisper-cli /usr/local/bin/whisper && \
    cp build/src/libwhisper.so* /usr/local/lib/ 2>/dev/null || true && \
    cp ggml/include/ggml.h /usr/local/include/ 2>/dev/null || cp ggml.h /usr/local/include/ && \
    cp include/whisper.h /usr/local/include/ 2>/dev/null || cp whisper.h /usr/local/include/ && \
    ldconfig

# Download and build FFmpeg 8.0 from release branch
RUN git clone --depth 1 --branch release/8.0 https://github.com/FFmpeg/FFmpeg.git ffmpeg-8.0 && \
    cd ffmpeg-8.0 && \
    ./configure \
        --enable-gpl \
        --enable-version3 \
        --enable-nonfree \
        --disable-debug \
        --disable-ffplay \
        --enable-libx264 \
        --enable-libx265 \
        --enable-libmp3lame \
        --enable-libopus \
        --enable-libvorbis \
        --enable-libvpx \
        --enable-libfdk-aac \
        --enable-libass \
        --enable-libfreetype \
        --enable-gnutls && \
    make -j$(nproc) && \
    make install && \
    ldconfig

# Create working directory
WORKDIR /workspace

# Copy scripts and examples
COPY . .

# Download a sample Whisper model
RUN mkdir -p models && \
    wget -O models/ggml-base.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin

CMD ["/bin/bash"]