# Based on https://gitlab.com/to1ne/literate-dotfiles/blob/master/Makefile
# gnu make functions: https://www.gnu.org/software/make/manual/html_node/Functions.html
XDG_CONFIG_HOME ?= ${HOME}/.config
XDG_DATA_HOME ?= ${HOME}/.local/share
MKLINK := ln -svTf
CWD := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))


all: dotfiles-priv bash fish git herdr nvim tmux vim links


#== dotfiles-priv ======================================================================================================
dotfiles-priv: ${XDG_CONFIG_HOME}/dotfiles-priv
${XDG_CONFIG_HOME}/dotfiles-priv:
	if [ ! -d $@ ]; then git clone git@github.com:kshenoy/dotfiles-priv $@; fi


#== bash ===============================================================================================================
bash: ${HOME}/.bashrc ${XDG_DATA_HOME}/bash_history
${HOME}/.bashrc:
	@${MKLINK} ${CWD}/bash/bashrc $@
${XDG_DATA_HOME}/bash_history:
	@mkdir -p $@


#== fish ===============================================================================================================
# Link only what is tracked: fish keeps fish_variables, themes/ and Fisher's installed plugins in the same directory
fish: $(addprefix ${XDG_CONFIG_HOME}/fish/,config.fish conf.d functions)
${XDG_CONFIG_HOME}/fish/%:
	@mkdir -p $(dir $@)
	@${MKLINK} ${CWD}/fish/$* $@


#== git ================================================================================================================
git: ${XDG_CONFIG_HOME}/git
${XDG_CONFIG_HOME}/git:
	@${MKLINK} ${CWD}/git $@


#== herdr ==============================================================================================================
# Link only the config file: herdr keeps its sockets, logs and session state in the same directory
herdr: ${XDG_CONFIG_HOME}/herdr/config.toml
${XDG_CONFIG_HOME}/herdr/config.toml:
	@mkdir -p $(dir $@)
	@${MKLINK} ${CWD}/herdr/config.toml $@


#== nvim =================================================================================================================
nvim: ${XDG_CONFIG_HOME}/nvim
${XDG_CONFIG_HOME}/nvim:
	@${MKLINK} ${CWD}/nvim $@


#== tmux ===============================================================================================================
tmux: ${XDG_CONFIG_HOME}/tmux
${XDG_CONFIG_HOME}/tmux:
	@${MKLINK} ${CWD}/tmux $@


#== vim ================================================================================================================
vim: ${HOME}/.vim ${HOME}/.local/bin/vile ${HOME}/.local/bin/vim_merge vim/pack/rc_local
${HOME}/.vim:
	@${MKLINK} ${CWD}/vim $@
${HOME}/.local/bin/vile:
	@${MKLINK} ${CWD}/scripts/vile $@
${HOME}/.local/bin/vim_merge:
	@${MKLINK} ${CWD}/scripts/vim_merge $@
vim/pack/rc_local:
	@${MKLINK} ${XDG_CONFIG_HOME}/dotfiles-priv/$@ $@


#== links ===============================================================================================================
links: ${XDG_CONFIG_HOME}/bat ${HOME}/.ssh/config ${HOME}/.Xresources ${HOME}/.ctags ${HOME}/.local/bin/rgf ${HOME}/.unison ${HOME}/pipe
${XDG_CONFIG_HOME}/bat:
	@${MKLINK} ${CWD}/bat $@
${HOME}/.ssh/config:
	@mkdir -p $(dir $@)
	@${MKLINK} ${XDG_CONFIG_HOME}/dotfiles-priv/ssh/config $@
${HOME}/.Xresources:
	@${MKLINK} ${CWD}/Xresources $@
${HOME}/.ctags:
	@${MKLINK} ${CWD}/ctags/config.ctags $@
${HOME}/.local/bin/rgf:
	@${MKLINK} ${CWD}/scripts/rgf $@
${HOME}/.unison:
	@${MKLINK} ${CWD}/unison $@
${HOME}/pipe:
	if [ ! -p $@ ]; then mkfifo $@; fi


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
