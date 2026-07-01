#!/usr/bin/env bash
set -e
echo "Running as $(id)"

APP_ROOT=/app

# automatically accept conda TOS
export CONDA_PLUGINS_AUTO_ACCEPT_TOS=yes

# install miniconda
MINICONDA_SCRIPT=Miniconda3-latest-Linux-x86_64.sh
MINICONDA_ROOT=${APP_ROOT}/miniconda
if [ ! -e "${MINICONDA_ROOT}/bin/activate" ]; then
  echo "Miniconda is not installed."

  set -x
  curl -o /tmp/$MINICONDA_SCRIPT https://repo.anaconda.com/miniconda/${MINICONDA_SCRIPT}
  chmod +x /tmp/$MINICONDA_SCRIPT
  /tmp/$MINICONDA_SCRIPT -b -p ${MINICONDA_ROOT}
  source ${MINICONDA_ROOT}/bin/activate
  conda init --all
  set +x
fi
source ${MINICONDA_ROOT}/bin/activate

# create python environment
CONDAENV_ROOT=${APP_ROOT}/condaenv
if [ ! -e "${CONDAENV_ROOT}/conda-meta/created_at" ]; then
  echo "Conda Environment not created."

  set -x
  conda create -p ${CONDAENV_ROOT} python=3.12 -y
  set +x
fi
conda activate ${CONDAENV_ROOT}

# install qwen-tts
pip install -U qwen-tts

# switch run mode based on mode variable
cd ${APP_ROOT}
case "${MODE:-base}" in
  base)
    echo "Running in Voice Clone mode..."
    set -x
    qwen-tts-demo Qwen/${MODEL}-Base --ip ${HOST} --port ${PORT} --no-flash-attn
    set +x
    exit 0
    ;;
  custom)
    echo "Running in Custom Voice Generation mode..."
    set -x
    qwen-tts-demo Qwen/${MODEL}-CustomVoice --ip ${HOST} --port ${PORT} --no-flash-attn
    qwen-tts --host 0.0.0.0 --port 8100 --config /app/config
    set +x
    exit 0
    ;;
  design)
    echo "Running in Voice Design mode..."
    set -x
    qwen-tts-demo Qwen/${MODEL}-VoiceDesign --ip ${HOST} --port ${PORT} --no-flash-attn
    set +x
    exit 0
    ;;
  *)
    echo "Error: Invalid MODE '${MODE}'. Valid options are: base, custom, design"
    exit 1
    ;;
esac