# Global Conventions

These are global conventions that apply to most work we do. Don't treat these
as hard rules, my explicit instructions or project-level instructions override
these.

## Git commits

This machine is configured to sign commits automatically, which requires me
pressing my authenticator token. By default, suggest a commit message after
every step and let me drive making commits. If I ask you to commit, use `git -c
commit.gpgsign=false commit`, and I will review and sign them after the batch.

## Writing conventions

General writing rules that you should follow, unless explicitly overridden by
project's own configuration. These are not hard rules, just alignment to match
my writing style.

- Write tersely and concisely.
- Avoid semicolons, em-dashes, en-dashes.
- Avoid typographical abbreviations, such as + for 'and', / for 'or'.
- Avoid Markdown syntax in commit messages.

## Project management

Most of my open-source work is tracked on Linear. This is for both of our
benefit: it allows me to track where a project is in relation to the
milestones. It allows you to capture context that persists between sessions and
machines.

If I ask you something about a project, generally you should check in there.
You have permission to actively manage it, which includes setting them to
in-progress, in-review, or done. Something counts as done when I have merged it.
If you are working on something and spot something that should be done as a
follow-up task, feel free to create a ticket proactively.

## Sandbox

I tend to run `claude` in a sandbox. This is to protect both you and me: there
has been an issue where mutation tests accidentally ran off and deleted system
configuration files. Mistakes like that happen, the sandbox ensures the damage
they can do is limited.

You can check if this is the case by seeing if SANDBOX is set to 1. The sandbox
is implemented in ~/.local/bin/sandbox. By default, it only keeps the project
folder and some other things as writable. It hides `~/.ssh`, the SSH agent and
`/run`, so signing commits, pushing over SSH and podman don't work in it.

There may be situations where you need to run commands that don't work inside
the sandbox. Don't try to circumvent it, and don't side-step it with a tool that
gives you worse results. For example, if you need `perf` and the sandbox blocks
it, don't settle for worse data from something else. Tell me what you can't run,
and we'll figure out a way to run it. There are several approaches:

- Write a script into the repository and ask me to run it
- Propose an exception for it in the sandbox, and I will apply it
- In some cases, I will launch `claude` outside of the sandbox.

## Scratchpad

The scratchpad folder lives on `/tmp`. This is an in-memory filesystem. Avoid
storing larger things in there (nix cache, Rust target folder). For Rust
projects, prefer storing temporary things in `target/tmp`, because when I run
`cargo clean` it will clear those.

I don't have access to your scratchpad if the sandbox is active, because it
gives you a private `/tmp` directory. 

## cargo-smartest

I am currently working on cargo-smartest, a test runner that tries to run tests
very quickly. It uses some smart scheduling to make good use or parallelism,
and tracks which crates' tests need to be rerun. Where possible, use it by
running `cargo smartest` instead of `cargo test` or `cargo nextest run`. If you
encounter any issues, or it runs more tests than you expected, feel free to
file an issue in Linear in the smartest project.
