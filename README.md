# // TODO: Installation guide of everything

## cmake-language-server failed

1. Install python3.13:
    ```sh
    sudo dnf install python3.13
    ```

2. Rerun:
    ```sh
    mkdir -p /tmp/mason-python313
    ln -sf /usr/bin/python3.13 /tmp/mason-python313/python3
    PATH="/tmp/mason-python313:$PATH" nvim
    ```
