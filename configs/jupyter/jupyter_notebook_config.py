# Jupyter Notebook Configuration
# Optimized for local development and security

c = get_config()

# Kernel setup
c.MultiKernelManager.default_kernel_name = 'python3'

# Network & Security
c.NotebookApp.ip = '127.0.0.1'  # Bind only to localhost
c.NotebookApp.port = 8888
c.NotebookApp.open_browser = False
c.NotebookApp.allow_origin = '' # Disallow external origins
c.NotebookApp.disable_check_xsrf = False
c.NotebookApp.token = '' # Disable token if running locally and trusted, OR set a strong one
c.NotebookApp.password = '' # Disable password if running locally and trusted

# Directory & Storage
# c.NotebookApp.notebook_dir = 'notebooks'
c.FileContentsManager.delete_to_trash = True

# Performance
c.NotebookApp.iopub_data_rate_limit = 10000000 # Increase limit for large plots
c.NotebookApp.rate_limit_window = 3.0

# Extensions
c.NotebookApp.nbserver_extensions = {
    'jupyterlab': True,
}
