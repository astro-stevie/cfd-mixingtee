# Course cluster

`sync.sh` copies one case at a time between this repository and the course
server. Git keeps the history of the case inputs, rsync moves the files, and
the local copy is the one to edit.

The server is only reachable from the TU Wien network or through the TU Wien VPN.

## One-time set-up

Create a key (choose a passphrase) and install it on the server. The server
password is needed once. All login details are on page 2 of the course sheet
`cfd-project/mostbasiclinuxcommands_w2026-27.pdf`, which is not in Git. Keep them
out of tracked files: this repository is public.

```sh
ssh-keygen -t ed25519 -f ~/.ssh/id_cfd_student
ssh-copy-id -i ~/.ssh/id_cfd_student.pub cfd-student
```

This uses a `cfd-student` entry in `~/.ssh/config`:

```
Host cfd-student
  HostName <server>
  User <user>
  IdentityFile ~/.ssh/id_cfd_student
  IdentitiesOnly yes
  ControlMaster auto
  ControlPath ~/.ssh/cm-%r@%h:%p
  ControlPersist 10m
  ServerAliveInterval 60
```

## Workflow

From the repository root; add `-n` to `push` or `pull` for a dry run:

```sh
cluster/sync.sh push t-junction     # inputs and mesh to the cluster
ssh cfd-student                     # then: cd cfd-mixingtee/t-junction
                                    #       qsub <jobscript>, qstat, qdel <id>
cluster/sync.sh pull t-junction     # results back
```

- `push` sends everything except results, logs, `processor*/` and the Gmsh
  `.msh` file. It never deletes anything on the cluster, so files removed or
  renamed locally have to be removed there by hand.
- `pull` fetches only time directories, `postProcessing/`, `log.*` and the job
  output (`*.o<id>`). It cannot overwrite local inputs. Run `reconstructPar` in
  the job first, because `processor*/` is not fetched.

`CLUSTER_HOST` and `CLUSTER_DIR` override the SSH alias and the remote directory
(default `~/cfd-mixingtee`).

## Rules and open points

From the same sheet (dated 30.10.2026), which also has a sample job script:

- At most 3 jobs per user/group, 4 cores per job and 3 days per job. Longer jobs are
  killed, so write intermediate results.
- No large jobs on the login node.
- The server is temporary; the final one is to be announced.

The sample job script loads OpenFOAM 10, while the local version is 14.
`foamRun -solver incompressibleFluid` does not exist in 10, which uses `simpleFoam`.
Check the installed versions with `ls /opt` on the server before writing the solver
dictionaries.
