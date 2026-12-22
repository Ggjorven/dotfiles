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

3. In Neovim, run `:MasonInstall cmake-language-server`.

4. If the server fails with `cannot import name 'LanguageServer' from 'pygls.server'`, install a compatible dependency in its Mason environment:
    ```sh
    ~/.local/share/nvim/mason/packages/cmake-language-server/venv/bin/python -m pip install 'pygls>=1.1.1,<2'
    ```

Restart Neovim afterwards. You may need to repeat this step if Mason reinstalls or updates the server.
