# common

Shared task files used by other roles through `include_role` with
`tasks_from`. Not listed in `site.yml`.

- `move_aside`: rename old files to `<file>.bak-<timestamp>`
- `remind`: queue a reminder, printed together with the others at the end
  of the run
