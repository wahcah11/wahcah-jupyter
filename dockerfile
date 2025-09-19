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
