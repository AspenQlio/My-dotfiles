#!/bin/bash
# Restaura el tema "Nothing" (Blanco, gris, rojo) y las configuraciones personalizadas

echo "Restaurando configuración de Starship (Prompt)..."
cp ~/My-dotfiles/.config/ryoku_overrides/starship.toml ~/.config/starship.toml

echo "Restaurando configuración de Fastfetch..."
mkdir -p ~/.config/fastfetch
cp ~/My-dotfiles/.config/ryoku_overrides/fastfetch_config.jsonc ~/.config/fastfetch/config.jsonc

echo "Restaurando configuración de Kitty (Transparencia y Colores)..."
mkdir -p ~/.config/kitty
cp ~/My-dotfiles/.config/ryoku_overrides/kitty_user.conf ~/.config/kitty/user.conf
killall -SIGUSR1 kitty 2>/dev/null

echo "¡Restauración completada!"
