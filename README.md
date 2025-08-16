# FFmpeg 8.0 + Whisper.cpp Test Environment

Este projeto fornece um ambiente Docker para testar o FFmpeg 8.0 com a integração do whisper.cpp para transcrição de áudio.

## 🚀 Início Rápido

### Pré-requisitos
- Docker
- Docker Compose

### Construir e Executar

**Linux/MacOS:**
```bash
# Construir a imagem Docker
docker-compose build

# Executar o container
docker-compose up -d

# Acessar o container
docker-compose exec ffmpeg-whisper bash
```

**Windows (PowerShell/CMD):**
```powershell
# Construir a imagem Docker
docker-compose build

# Executar o container
docker-compose up -d

# Acessar o container
docker exec -it ffmpeg-whisper-test bash
```

## 📁 Estrutura do Projeto

```
ffmpeg_whisper/
├── Dockerfile              # Imagem com FFmpeg 8.0 + whisper.cpp
├── docker-compose.yml      # Configuração do Docker Compose
├── scripts/                # Scripts de teste e benchmark
│   ├── test_whisper.sh     # Teste básico do whisper
│   └── benchmark.sh        # Benchmark de diferentes modelos
├── audio/                  # Coloque seus arquivos de áudio aqui
├── output/                 # Resultados das transcrições
└── README.md              # Este arquivo
```

## 🎵 Testando com Seus Arquivos de Áudio

1. Coloque seus arquivos de áudio na pasta `audio/`
2. Execute o container:
   ```bash
   docker-compose exec ffmpeg-whisper bash
   ```
3. Execute o script de teste:
   ```bash
   ./scripts/test_whisper.sh
   ```

## 🏃 Scripts Disponíveis

### test_whisper.sh
Script básico que:
- Verifica a instalação do FFmpeg e whisper.cpp
- Processa todos os arquivos na pasta `audio/`
- Gera transcrições na pasta `output/`

```bash
./scripts/test_whisper.sh
```

### benchmark.sh
Script de benchmark que:
- Testa diferentes modelos do Whisper (tiny, base, small)
- Mede o tempo de processamento
- Salva resultados comparativos

```bash
./scripts/benchmark.sh
```

## 🛠️ Comandos Úteis

### Verificar versão do FFmpeg
```bash
ffmpeg -version
```

### Transcrever um arquivo específico
```bash
# Com detecção automática de idioma
whisper -m /workspace/models/ggml-base.bin -f /workspace/audio/seu_arquivo.wav -l auto -otxt

# Especificando português brasileiro
whisper -m /workspace/models/ggml-base.bin -f /workspace/audio/seu_arquivo.wav -l pt -otxt

# Para arquivos OGG (converte automaticamente)
ffmpeg -i /workspace/audio/arquivo.ogg -ar 16000 -ac 1 /workspace/audio/arquivo.wav -y
whisper -m /workspace/models/ggml-base.bin -f /workspace/audio/arquivo.wav -l pt -otxt
```

### Converter áudio para formato compatível
```bash
ffmpeg -i input.mp3 -ar 16000 -ac 1 -c:a pcm_s16le output.wav
```

## 📊 Modelos Whisper Disponíveis

| Modelo | Tamanho | Velocidade | Precisão |
|--------|---------|------------|----------|
| tiny   | ~39 MB  | Muito rápida | Básica |
| base   | ~142 MB | Rápida     | Boa    |
| small  | ~466 MB | Média      | Muito boa |

## 🐛 Troubleshooting

### Container não inicia
```bash
# Verificar logs
docker-compose logs

# Reconstruir a imagem
docker-compose build --no-cache
```

### Erro de permissão nos scripts
```bash
# Linux/Mac
chmod +x scripts/*.sh

# Windows: os scripts devem funcionar automaticamente
```

### Comandos não funcionam no Windows Git Bash
Use PowerShell ou CMD ao invés do Git Bash:
```powershell
# PowerShell/CMD
docker exec ffmpeg-whisper-test whisper --help

# Ao invés de (Git Bash - pode ter problemas)
docker-compose exec ffmpeg-whisper bash
```

### Modelos não baixam
- Verifique sua conexão com a internet
- Os modelos são baixados automaticamente na primeira execução

## 🤝 Contribuindo

1. Fork o projeto
2. Crie uma branch para sua feature
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## 📄 Licença

Este projeto é apenas para testes e demonstração. Verifique as licenças individuais do FFmpeg e whisper.cpp para uso em produção.

## 🔗 Links Úteis

- [FFmpeg 8.0 Release Notes](https://ffmpeg.org/releases/ffmpeg-8.0.html)
- [Whisper.cpp GitHub](https://github.com/ggerganov/whisper.cpp)
- [Modelos Whisper](https://huggingface.co/ggerganov/whisper.cpp)