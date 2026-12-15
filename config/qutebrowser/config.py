# qutebrowser config — load the Noctalia-generated color theme.
# Generated colors live in noctalia/colors.py (written by the Noctalia
# qutebrowser template). Keep config.load_autoconfig at the bottom so runtime
# settings (autoconfig.yml) win over these hardcoded values after a reload.

config.source('noctalia/colors.py')

# Avoid stealing window focus when Noctalia sends :config-source via IPC.
c.new_instance_open_target = 'tab-silent'
c.auto_save.session = True

config.load_autoconfig(True)
