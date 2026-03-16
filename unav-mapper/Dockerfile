FROM nvidia/cuda:12.6.3-cudnn-devel-ubuntu22.04

# 1. Install Linux utilities and required C++ libraries (Eigen3, Ceres, CMake)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        wget \
        git \
        vim \
        cmake \
        libeigen3-dev \
        libceres-dev \
    && rm -rf /var/lib/apt/lists/*

# 2. Install Miniconda in /opt/conda
ENV CONDA_DIR=/opt/conda
RUN wget --quiet https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh && \
    bash /tmp/miniconda.sh -b -p $CONDA_DIR && \
    rm /tmp/miniconda.sh
ENV PATH=$CONDA_DIR/bin:$PATH

# 3. Copy Conda environment file
COPY environment.yml /tmp/environment.yml

# 4. Create Conda environment and clean up
RUN conda env create -f /tmp/environment.yml && conda clean -afy

# 5. Set the default shell to use the 'unav' conda environment
SHELL ["conda", "run", "-n", "unav", "/bin/bash", "-c"]

# 6. Set working directory and copy all project files
WORKDIR /workspace
COPY . /workspace
RUN rm -f /workspace/config.py  # Remove sensitive config if needed

# 7. Install external/private Python packages (without dependencies)
RUN pip install --no-deps git+https://github.com/endeleze/UNav.git

# 8. Set default entrypoint: activate environment and run batch script
CMD ["bash", "-c", "source /opt/conda/etc/profile.d/conda.sh && conda activate unav && python run_mapper.py"]
