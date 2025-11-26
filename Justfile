set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

justfile_dir := justfile_directory()
scripts_dir := justfile_dir + "/scripts"
ansible_dir := justfile_dir + "/ansible"

default := "help"

help:
    @printf 'Portable Env Orchestrator\n'
    @printf '\n'
    @printf 'Development Container Commands:\n'
    @printf '  just develop <project>      Start/attach to dev container for <project>\n'
    @printf '  just build <project>        Rebuild dev container image for <project>\n'
    @printf '  just stop <project>         Stop dev container for <project>\n'
    @printf '  just clean <project>        Remove dev container and image for <project>\n'
    @printf '  just logs <project>         Show logs for dev container\n'
    @printf '\n'
    @printf 'System Commands:\n'
    @printf '  just install                Ensure host prerequisites (Ansible, Parallels CLI, etc.)\n'
    @printf '\n'
    @printf 'Desktop VM Commands:\n'
    @printf '  just desktop build          Build or refresh the global Ubuntu Desktop ISO artefacts\n'
    @printf '  just desktop update         Push configuration updates to all managed Desktop VMs\n'
    @printf '  just desktop create <name>  Create a Parallels VM for <name> using the latest ISO\n'
    @printf '  just desktop start <name>   Start an existing Parallels VM for <name>\n'
    @printf '  just desktop verify <name>  Verify VM has all tools installed correctly\n'
    @printf '  just desktop doctor         Verify host prerequisites for the desktop workflow\n'

install:
    {{scripts_dir}}/install.sh {{ansible_dir}}

# Start or attach to a development container
develop project:
    {{scripts_dir}}/develop.sh {{justfile_dir}} {{project}}

# Rebuild the development container image
build project:
    {{scripts_dir}}/develop-build.sh {{justfile_dir}} {{project}}

# Stop a development container
stop project:
    {{scripts_dir}}/develop-stop.sh {{justfile_dir}} {{project}}

# Remove container and image for a project
clean project:
    {{scripts_dir}}/develop-clean.sh {{justfile_dir}} {{project}}

# Show container logs
logs project:
    {{scripts_dir}}/develop-logs.sh {{justfile_dir}} {{project}}

desktop action='help' project='':
    @case "{{action}}" in \
        build) {{scripts_dir}}/desktop-build.sh {{ansible_dir}} ;; \
        update) {{scripts_dir}}/desktop-update.sh {{ansible_dir}} ;; \
        create) if [ -z "{{project}}" ]; then printf 'error: project name required\n' >&2; exit 1; fi; {{scripts_dir}}/desktop-create.sh {{ansible_dir}} {{project}} ;; \
        start) if [ -z "{{project}}" ]; then printf 'error: project name required\n' >&2; exit 1; fi; {{scripts_dir}}/desktop-start.sh {{ansible_dir}} {{project}} ;; \
        verify) if [ -z "{{project}}" ]; then printf 'error: project name or IP required\n' >&2; exit 1; fi; {{scripts_dir}}/desktop-verify.sh {{project}} ;; \
        doctor) {{scripts_dir}}/desktop-doctor.sh {{ansible_dir}} ;; \
        help|'' ) just help ;; \
        * ) if [ -z "{{project}}" ]; then {{scripts_dir}}/desktop-start.sh {{ansible_dir}} {{action}}; else printf 'error: unknown desktop action \"%s\"\n' "{{action}}" >&2; exit 1; fi ;; \
    esac

