Untuk menggunakan GPU Nvidia dengan Docker, Anda perlu menambahkan beberapa konfigurasi dan memanfaatkan **NVIDIA Container Toolkit**. Secara default, Docker tidak langsung mendukung akselerasi GPU, tetapi dengan toolkit ini, Anda dapat menjalankan kontainer Docker yang dapat mengakses GPU Nvidia.

Berikut adalah langkah-langkah untuk memastikan Dockerfile Anda mendukung penggunaan GPU Nvidia.

### 1. **Install NVIDIA Driver dan CUDA**

Sebelum Anda dapat menggunakan GPU Nvidia dalam Docker, pastikan driver Nvidia dan CUDA sudah terpasang di VPS atau mesin yang Anda gunakan.

* **Instalasi Driver Nvidia**:
  Anda dapat menginstal driver Nvidia terbaru dengan mengikuti panduan di [situs resmi Nvidia](https://www.nvidia.com/Download/index.aspx) atau menggunakan repositori distribusi Anda. Misalnya, untuk Ubuntu:

  ```bash
  sudo apt install nvidia-driver-460  # Sesuaikan versi dengan GPU Anda
  ```

* **Instalasi CUDA**:
  CUDA diperlukan untuk komputasi berbasis GPU. Jika Anda memerlukan CUDA, Anda dapat menginstalnya dengan mengikuti petunjuk di [situs NVIDIA CUDA](https://developer.nvidia.com/cuda-downloads).

### 2. **Install NVIDIA Container Toolkit**

Untuk menjalankan container Docker dengan akses ke GPU, Anda perlu menginstal **NVIDIA Container Toolkit**. Berikut adalah langkah-langkah untuk instalasi toolkit ini:

```bash
# Tambahkan repositori paket dari NVIDIA
sudo mkdir -p /etc/systemd/system/docker.service.d
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo tee /etc/apt/trusted.gpg.d/nvidia.asc
curl -s -L https://nvidia.github.io/nvidia-docker/debian9/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list

# Perbarui daftar paket dan instal toolkit
sudo apt update
sudo apt install -y nvidia-docker2

# Restart layanan Docker untuk menerapkan perubahan
sudo systemctl restart docker
```

### 3. **Perbarui Dockerfile untuk Mendukung GPU**

Dengan `nvidia-docker` diinstal, Anda tidak perlu banyak perubahan di dalam `Dockerfile` itu sendiri, karena yang diperlukan adalah pengaturan untuk mengakses GPU pada saat menjalankan container.

Namun, Anda perlu menggunakan **NVIDIA CUDA base image** atau **NVIDIA Runtime** saat menjalankan container, untuk memastikan akses ke GPU.

Berikut adalah contoh `Dockerfile` yang akan menggunakan CUDA dan GPU Nvidia:

**`Dockerfile` (Update untuk mendukung GPU)**

```dockerfile
# Gunakan base image yang sudah mendukung CUDA
FROM nvidia/cuda:12.2.0-base-ubuntu20.04

# Instal dependencies Python
RUN apt-get update && apt-get install -y \
    python3.12 \
    python3.12-pip \
    python3.12-dev \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Menyalin file requirements.txt ke dalam container
COPY requirements.txt .

# Install dependencies Python
RUN pip3 install --no-cache-dir -r requirements.txt

# Install Jupyter Lab
RUN pip3 install jupyterlab

# Set environment variable untuk password Jupyter Lab
ARG PASSWORD
RUN python3 -c "from jupyter_server.auth import passwd; print(passwd('$PASSWORD'))" > /root/.jupyter/jupyter_notebook_config.json

# Membuka port 8888 untuk Jupyter Lab
EXPOSE 8888

# Menjalankan Jupyter Lab
CMD ["jupyter-lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root"]
```

**Penjelasan**:

* Saya mengganti base image menjadi `nvidia/cuda`, yang secara otomatis memiliki dukungan untuk GPU Nvidia dan CUDA.
* Dockerfile ini akan menginstal Python dan semua dependensi dari `requirements.txt`, serta Jupyter Lab.
* Untuk menggunakan GPU, Anda akan mengonfigurasi container saat dijalankan dengan opsi `--runtime=nvidia`.

### 4. **Menjalankan Docker Container dengan Akses GPU**

Setelah Anda berhasil membangun Docker image dengan perintah:

```bash
docker build --build-arg PASSWORD="yourpassword" -t jupyter-gpu .
```

Untuk menjalankan container dengan akses ke GPU, gunakan perintah berikut:

```bash
docker run --runtime=nvidia -p 8888:8888 jupyter-gpu
```

Perintah `--runtime=nvidia` memberitahu Docker untuk menggunakan NVIDIA runtime dan memberi akses ke GPU pada container.

### 5. **Verifikasi Akses GPU di dalam Container**

Jika semuanya sudah terkonfigurasi dengan benar, Anda dapat memverifikasi apakah GPU tersedia di dalam container dengan menjalankan perintah berikut di dalam kontainer:

```bash
docker run --runtime=nvidia --rm nvidia/cuda:12.2.0-base nvidia-smi
```

Perintah ini akan menunjukkan status GPU dan informasi lainnya, yang menandakan bahwa GPU dapat diakses.

### 6. **Menjalankan dengan Docker Compose (Opsional)**

Jika Anda ingin menggunakan `docker-compose.yml`, Anda bisa menambahkan pengaturan runtime untuk GPU.

**Contoh `docker-compose.yml`**

```yaml
version: "3.8"
services:
  jupyter:
    build:
      context: .
      dockerfile: Dockerfile
      args:
        PASSWORD: "yourpassword"  # Ganti dengan password yang diinginkan
    container_name: jupyter-gpu
    runtime: nvidia  # Menambahkan opsi runtime untuk menggunakan GPU
    ports:
      - "8888:8888"
    environment:
      - JUPYTER_TOKEN=${PASSWORD}
    volumes:
      - ./data:/app
    networks:
      - jupyter-network

  nginx:
    image: nginx:latest
    container_name: nginx-proxy
    ports:
      - "80:80"
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf
    depends_on:
      - jupyter
    networks:
      - jupyter-network

networks:
  jupyter-network:
    driver: bridge
```

Jangan lupa untuk menambahkan `runtime: nvidia` di bagian service `jupyter` pada file `docker-compose.yml`.

### 7. **Final Check**

Jika Anda telah mengikuti semua langkah dengan benar, Anda akan bisa menjalankan container dengan akses ke GPU Nvidia, dan bisa menjalankan aplikasi berbasis GPU seperti TensorFlow atau PyTorch di dalam Jupyter Lab.

Jika ada masalah lebih lanjut atau hal lain yang perlu penyesuaian, beri tahu saya!
