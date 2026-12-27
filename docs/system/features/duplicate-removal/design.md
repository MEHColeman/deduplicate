# Duplicate removal — design

## Decisions

- **DES-1 — Files are matched by size, then by SHA-512 hash.** A file whose size no other file has is never read for a hash. The alternative, hashing every file, reads files that cannot have a duplicate. Serves: REQ-F-2.
- **DES-2 — Equal hashes are not enough to delete.** The bytes are compared first, and different bytes remove both cache entries. The alternative, trusting the hash, deletes the wrong file when a cache entry is wrong. Serves: REQ-F-3.
- **DES-3 — Files are opened with no-follow and non-blocking flags.** A file can be swapped for a link or a pipe after its details were read. Serves: REQ-F-5.
- **DES-4 — Nothing is printed between the comparison and the delete.** Slow output would widen that gap. Serves: REQ-F-3.
- **DES-5 — Names are printed through one module, `Printable`.** The alternative, printing names as they are, lets a name act on the terminal. Serves: REQ-U-3.
- **DES-6 — A folder is read once before it is walked.** The standard library's `Find` passes over some unreadable folders without a message and stops the run on others. Serves: REQ-F-6.

## Superseded decisions

None.
