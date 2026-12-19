#!/bin/zsh

_cc_source_once "config.zsh"
_cc_source_once "rename.zsh"
_cc_source_once "detect_and_set_theme.zsh"

_cc_source_once "network/init.zsh"

_cc_lazy::function cc_plugin "plugins/init.zsh"
_cc_lazy::function update "update.zsh"
_cc_lazy::functions "file-shotcut.zsh" note config

_cc_source_once "setup/init.zsh"

_cc_lazy::function cc_launchagents "launchagents.zsh"
