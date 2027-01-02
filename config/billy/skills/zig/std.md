# Zig std notes

Checked against Zig 0.17.0. Old names that are only deprecated are left to `std.sh deprecated`.

After switching models, run a task with this file empty; keep the entries the model suggests.

- `@cImport` is removed. For a small C library, declare what is used with `extern fn`,
  `extern struct` and `extern union`; no include path is needed. `b.addTranslateC` exists but is
  deprecated.
- `main` takes the process's setup:
  `pub fn main(init: std.process.Init) !void`, with `init.io`, `init.gpa`, `init.arena`
  (`.allocator()`), `init.environ_map` and `init.minimal.args`.
- Anything that does I/O takes an `io: std.Io` argument. Files and directories are `std.Io.Dir`
  and `std.Io.File`; what is left of `std.fs` is deprecated.
  - `std.Io.Dir.cwd()`, `dir.openDir(io, path, .{ .iterate = true })`, `dir.close(io)`,
    `dir.iterate()` then `try it.next(io)`, `dir.createDirPath(io, path)`,
    `dir.deleteFile(io, path)`, `dir.deleteTree(io, path)`.
  - `dir.readFileAlloc(io, path, gpa, .limited(max_bytes))`,
    `dir.writeFile(io, .{ .sub_path = path, .data = bytes })`.
  - Atomic write: `var atomic = try dir.createFileAtomic(io, path, .{ .replace = true });`,
    `defer atomic.deinit(io);`, `var file = atomic.file.writer(io, &buffer);`, write to
    `file.interface`, then `try file.flush();` and `try atomic.replace(io);`.
  - Standard output: `var stdout = std.Io.File.stdout().writer(io, &buffer);`, write to
    `&stdout.interface`, and `flush` at the end.
- `std.ArrayList(T)` holds no allocator: start it as `.empty` and pass `gpa` to every call that
  allocates: `append(gpa, x)`, `appendSlice(gpa, xs)`, `print(gpa, fmt, args)`,
  `toOwnedSlice(gpa)`, `deinit(gpa)`. Hash maps are the same: `std.StringHashMapUnmanaged(V)` and
  `std.AutoHashMapUnmanaged(K, V)` start as `.empty`, then `put(gpa, k, v)` and `deinit(gpa)`.
- Random: `var seed_bytes: [8]u8 = undefined; io.random(&seed_bytes);` then
  `std.Random.DefaultPrng.init(std.mem.readInt(u64, &seed_bytes, .little))`. `prng.random()` gives
  the `std.Random` interface, whose `uintLessThan(T, n)` picks an index below `n`.
- Time: `std.Io.Clock.Timestamp.now(io, .awake).raw.nanoseconds` is an `i96`. `std.time.ns_per_s`
  is still there.
- `std.Io.Writer`:
  - `writeAll`, `writeByte`, `print`, `splatByteAll(byte, n)`, `flush`.
  - A writer over a buffer: `var out: std.Io.Writer = .fixed(&buffer);`, read back with
    `out.buffered()`.
  - A growing one: `var out: std.Io.Writer.Allocating = .init(gpa);`, write to `&out.writer`, read
    back with `out.written()`, and `out.deinit()` at the end.
  - One that drops everything: `std.Io.Writer.Discarding.init("")`.
- Formatting: `{s}` for strings, `{d}` for numbers, `{t}` for an enum's or an error's name, and `{f}`
  for a value with a `format` method. `std.fmt.bufPrint` is deprecated: use
  `std.mem.print(&buffer, fmt, args)`, which returns a slice of the buffer.
- `std.mem`: `find`, `findScalar`, `findScalarPos`, `trim`, `trimEnd`, `eql`, `startsWith`,
  `splitScalar`, `tokenizeScalar` and `tokenizeAny`. Use `tokenizeAny(u8, line, " \r\n")` when
  the last token may end at a newline; `tokenizeScalar(u8, line, ' ')` leaves the `\n` on it.
- Enums: `@backingInt(e)` and `@fromBackingInt(int)` replace `@intFromEnum` and `@enumFromInt`.
  `@fromBackingInt` takes exactly the backing type; convert a `usize` with `@intCast` first.
- `@typeInfo(F).@"fn".param_types` lists a function's parameters; there is no `params`.
- Wall-clock time: `std.Io.Clock.real.now(io)` is a `Timestamp`, which has no calendar fields, only
  `toSeconds`, `toMilliseconds` and friends. Turn seconds into a date with
  `std.time.epoch.EpochSeconds{ .secs = s }.getEpochDay()`, then `calculateYearDay()` for `.year`
  and `calculateMonthDay()` for `.month` and `.day_index` (0-based). The result is UTC; there is no
  timezone data in the std.
- Tests: `std.testing.allocator`, `std.testing.io`, `std.testing.tmpDir(.{})` (with
  `tmp.cleanup()` at the end and `tmp.dir` for the files), `expectEqualStrings`, `expectEqual`,
  `expectError`, `checkAllAllocationFailures`.
- `std.Io.Group`: `.init`, `async(io, f, args)` (returns void) and `concurrent(...)`
  (`ConcurrentError!void`). `f`'s return type must coerce to `Cancelable!void`, and the task is not
  guaranteed to have run until `await(io)` or `cancel(io)` is called. `std.testing.io` is an
  `Io.Threaded`, so group tasks run on threads.
- On wasm32-freestanding, `std.Io.Dir.cwd()` does not compile because `std.posix.AT` is missing,
  so a struct field like `dir: std.Io.Dir = std.Io.Dir.cwd()` fails even when files are never
  used. Give `dir` no default or wrap the default in a comptime check, and skip file I/O on wasm.
  `std.heap.wasm_allocator` is the allocator there.
- For a wasm build with JS imports and exported functions, set `exe.entry = .disabled`,
  `exe.import_symbols = true`, and list the exported names in
  `exe.root_module.export_symbol_names`. Plain `export fn` is pruned from the wasm exports
  otherwise. An `extern fn` becomes a host import in module `env` with the same name.
