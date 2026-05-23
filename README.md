# nvim

nvim config

一些nvim的配置

# 依赖软件包

不依赖任何软件包

# 依赖lsp

clangd

```bash
pipx install cmake-language-server
```

# 编译neovim

```bash
git clone https://github.com/neovim/neovim.git
cd neovim
git checkout stable
make CMAKE_BUILD_TYPE=Release
sudo make install
```

默认安装位置为`/usr/local`


