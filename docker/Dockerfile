FROM rocker/r-ver:4.3.3

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies for R packages and Jupyter
RUN apt-get update && apt-get install -y --no-install-recommends \
    # For R package compilation
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    # For parallel processing
    libzmq3-dev \
    # Python and Jupyter
    python3 \
    python3-pip \
    python3-venv \
    # Utilities
    procps \
    && rm -rf /var/lib/apt/lists/*

# Install R packages
# Install from CRAN: gamlss and parallel processing packages
RUN R -e "install.packages(c('gamlss', 'doSNOW', 'foreach'), repos='https://cloud.r-project.org/', dependencies=TRUE)"

# Install IRkernel for Jupyter R support
RUN R -e "install.packages('IRkernel', repos='https://cloud.r-project.org/')"

# Create Python virtual environment and install Jupyter
ENV VIRTUAL_ENV=/opt/venv
RUN python3 -m venv $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN pip install --no-cache-dir \
    notebook \
    jupyter

# Register R kernel with Jupyter (system-wide)
RUN R -e "IRkernel::installspec(user = FALSE)"

# Create mount point directories
RUN mkdir -p /project /data

# Set working directory
WORKDIR /project

# Copy entrypoint script
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose Jupyter port
EXPOSE 8888

# Set entrypoint
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# Default command: show help
CMD ["help"]
