# Example: programmatically start the editor (optional)
from unav.mapper.tools.i18n_label_web import run_server

run_server("/mnt/data/UNav-IO/data", use_nav=True, host="127.0.0.1", port=5001)
