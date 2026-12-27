# deduplicate — context

- **What it is for:** finding and deleting duplicate files across a set of folders.
- **Who it is for:** a person who runs it from a command line on their own files.
- **What limits it:**
  - It deletes files, so a wrong match loses data.
  - It needs Ruby 3.0 or later and the standard library only.
  - One file seen through two mounts cannot always be told from two copies.
