# Based on https://gitlab.com/to1ne/literate-dotfiles/blob/master/Makefile
# gnu make functions: https://www.gnu.org/software/make/manual/html_node/Functions.html
XDG_CONFIG_HOME ?= ${HOME}/.config
XDG_DATA_HOME ?= ${HOME}/.local/share
LOCAL_BIN := ${HOME}/.local/bin
MKLINK := ln -svTf
CWD := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

# Create the directory that will hold a file and link that one file into it. A directory is never linked, because
# tools write their own state next to their config (fish_variables, sockets, logs, plugins) and that must stay out of
# this repository.
link = @mkdir -p $(dir $@) && ${MKLINK} $(1) $@

# Plain `make` only prints the settings; name the machine: `make home` or `make work`
.DEFAULT_GOAL := info


home: dotfiles-priv fish git herdr nvim tmux links
work:               bash git herdr kitty nvim tmux links


#== dotfiles-priv ======================================================================================================
dotfiles-priv: ${XDG_CONFIG_HOME}/dotfiles-priv
${XDG_CONFIG_HOME}/dotfiles-priv:
	if [ ! -d $@ ]; then git clone git@github.com:kshenoy/dotfiles-priv $@; fi


#== bash ===============================================================================================================
bash: ${HOME}/.bashrc ${XDG_DATA_HOME}/bash_history
${HOME}/.bashrc:
	$(call link,${CWD}/bash/bashrc)
${XDG_DATA_HOME}/bash_history:
	@mkdir -p $@


#== fish ===============================================================================================================
FISH_FILES := config.fish $(patsubst ${CWD}/fish/%,%,$(wildcard ${CWD}/fish/conf.d/* ${CWD}/fish/functions/*))
fish: $(addprefix ${XDG_CONFIG_HOME}/fish/,${FISH_FILES})
$(addprefix ${XDG_CONFIG_HOME}/fish/,${FISH_FILES}): ${XDG_CONFIG_HOME}/fish/%:
	$(call link,${CWD}/fish/$*)


#== git ================================================================================================================
# At home, config is the one in this repository. At work, config is the work config, which is not managed here and
# includes this one as config.personal.
git: ${XDG_CONFIG_HOME}/git/ignore
${XDG_CONFIG_HOME}/git/ignore:
	$(call link,${CWD}/git/ignore)
home: ${XDG_CONFIG_HOME}/git/config
${XDG_CONFIG_HOME}/git/config:
	$(call link,${CWD}/git/config)
work: ${XDG_CONFIG_HOME}/git/config.personal
${XDG_CONFIG_HOME}/git/config.personal:
	$(call link,${CWD}/git/config)


#== herdr ==============================================================================================================
herdr: ${XDG_CONFIG_HOME}/herdr/config.toml
${XDG_CONFIG_HOME}/herdr/config.toml:
	$(call link,${CWD}/herdr/config.toml)


#== kitty ==============================================================================================================
# The themes are not kept here; they are downloaded from the official collection
KITTY_THEMES := Catppuccin-Frappe Nord
KITTY_THEMES_URL := https://raw.githubusercontent.com/kovidgoyal/kitty-themes/master/themes
KITTY_THEME_FILES := $(addsuffix .conf,$(addprefix ${XDG_CONFIG_HOME}/kitty/themes/,${KITTY_THEMES}))
kitty: ${XDG_CONFIG_HOME}/kitty/kitty.conf ${KITTY_THEME_FILES}
${XDG_CONFIG_HOME}/kitty/kitty.conf:
	$(call link,${CWD}/kitty/kitty.conf)
${KITTY_THEME_FILES}: ${XDG_CONFIG_HOME}/kitty/themes/%.conf:
	@mkdir -p $(dir $@)
	curl -fsSL -o $@.tmp ${KITTY_THEMES_URL}/$*.conf && mv $@.tmp $@


#== nvim ===============================================================================================================
# The nvim config is its own repository
nvim: ${XDG_CONFIG_HOME}/nvim
${XDG_CONFIG_HOME}/nvim:
	if [ ! -d $@ ]; then git clone git@github.com:kshenoy/LazyVim $@; fi


#== tmux ===============================================================================================================
TMUX_FILES := tmux.conf tmux_completion.bash
tmux: $(addprefix ${XDG_CONFIG_HOME}/tmux/,${TMUX_FILES}) ${LOCAL_BIN}/tmuxw
$(addprefix ${XDG_CONFIG_HOME}/tmux/,${TMUX_FILES}): ${XDG_CONFIG_HOME}/tmux/%:
	$(call link,${CWD}/tmux/$*)
${LOCAL_BIN}/tmuxw:
	$(call link,${CWD}/tmux/tmuxw)


#== links ==============================================================================================================
SCRIPTS := calc clod herdr-menu spin
links: ${XDG_CONFIG_HOME}/bat/config ${HOME}/.Xresources $(addprefix ${LOCAL_BIN}/,${SCRIPTS})
${XDG_CONFIG_HOME}/bat/config:
	$(call link,${CWD}/bat/config)
${HOME}/.Xresources:
	$(call link,${CWD}/Xresources)
$(addprefix ${LOCAL_BIN}/,${SCRIPTS}): ${LOCAL_BIN}/%:
	$(call link,${CWD}/scripts/$*)


#=======================================================================================================================
info:
	$(info EUID=${EUID})
	$(info XDG_CONFIG_HOME=${XDG_CONFIG_HOME})
	$(info XDG_DATA_HOME=${XDG_DATA_HOME})


test:
ifeq (${EUID},0)
	@echo EUID=${EUID}: Running root-specific stuff
else
	@echo EUID=${EUID}: Running non-root-specific stuff
endif
