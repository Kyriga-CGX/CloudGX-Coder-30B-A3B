Training QLoRA (Unsloth, ROCm, 1x 20GB):
- base coder 30B-A3B full in 4bit, 1 GPU
- 216 esempi (sistemi Unity 3D veri + identita CloudGX), r=16, 50 step
- loss 1.09 -> 0.50, VRAM 20.1 GB
- merge 16bit + export GGUF Q4_K_M
Prossimo giro: identita nel formato chat + dataset Unity reale.
