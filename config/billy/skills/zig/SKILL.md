---
name: zig
description: How to write Zig code. Read it before you write, change or review any Zig code or tests.
---

# Writing Zig

Zig's std changes from one version to the next, so what you remember of it may be out of date.
`std.md` in this skill's folder holds what earlier sessions found to differ. Read it, then write the
code and compile it, and look up only what the compiler rejects. `std.sh find <name>` shows where a
name is declared in the installed std, with its doc comment and signature.

Before you finish:

1. If the project has a `build.zig`, run `zig build` and its test step rather than `zig test` on one
   file. The build is what the project is checked with, and it can hold more than the tests, such
   as a format check or a linter.
2. Run `zig fmt` on every file you change. It also rewrites deprecated syntax into its current form.
3. Run `std.sh deprecated` on them: deprecated names still compile, so the compiler does not catch
   them.
4. Look back over the session for anything about the std you had to find out: each name you looked
   up, with `std.sh`, in the std source or another way, and each compile error from a std name you
   got wrong. End your reply by suggesting an entry in `std.md` for each that says what to use and
   what not to, so the next session does not look it up again. Also suggest changing any entry
   that turned out wrong for the installed `zig version`. Write none of it until the user agrees.
   With nothing to suggest, say nothing about `std.md`.

## Tests

Write one helper per kind of test. It takes the input and the expected output, sets everything up,
runs the code and checks that the result matches.

Run code that allocates under `std.testing.checkAllAllocationFailures`. It runs the code once, then
again with each allocation made to fail in turn, and reports any memory that is leaked on the way
out. This tests every `errdefer` without anyone having to write a test for it.

- The function it runs takes the allocator as its first parameter. The rest of the arguments are
  passed as a tuple.
- A failed allocation must come out as `error.OutOfMemory`. Write the output to a fixed buffer
  (`std.Io.Writer.fixed`) or an `std.ArrayList(u8)` taking the allocator under test, not to a
  `std.Io.Writer.Allocating`: that one turns a failed allocation into `error.WriteFailed`.

```zig
fn expectWords(text: []const u8, expected: []const u8) !void {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkWords, .{ text, expected });
}

fn checkWords(gpa: std.mem.Allocator, text: []const u8, expected: []const u8) !void {
    var words: Words = .{};
    defer words.deinit(gpa);
    try words.add(gpa, text);

    var buffer: [256]u8 = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    try words.write(&out);
    try std.testing.expectEqualStrings(expected, out.buffered());
}

test "words are split on spaces" {
    try expectWords("", "");
    try expectWords("one", "one\n");
    try expectWords("one two", "one\ntwo\n");
    try expectWords("  one   two ",
        \\one
        \\two
        \\
    );
}
```

An error the input should give is tested under `checkAllAllocationFailures` too. The check passes
`error.OutOfMemory` on so the failures it injects are seen, compares any other error with the one
expected, and fails when the code succeeds:

```zig
fn expectParseError(text: []const u8, expected: anyerror) !void {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkParseError, .{ text, expected });
}

fn checkParseError(gpa: std.mem.Allocator, text: []const u8, expected: anyerror) !void {
    var config = Config.parse(gpa, text) catch |err| switch (err) {
        error.OutOfMemory => return err,
        else => return std.testing.expectEqual(expected, err),
    };
    config.deinit(gpa);
    return error.TestExpectedError;
}
```

When code both reads and writes a format, what it writes must read back as the same data. Check
both in the test helper, and pick cases at the corners of the format: an empty name wherever a name
can appear (a section header as well as a key), an empty value, a repeated name, text before the
first header.

```zig
fn expectConfigTransform(text: []const u8, expected: []const u8) !void {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkConfigTransform, .{ text, expected });
}

fn expectConfigCanonical(text: []const u8) !void {
    try std.testing.checkAllAllocationFailures(std.testing.allocator, checkConfigTransform, .{ text, text });
}

fn checkConfigTransform(gpa: std.mem.Allocator, text: []const u8, expected: []const u8) !void {
    var config = try Config.parse(gpa, text);
    defer config.deinit(gpa);
    var buffer: [1024]u8 = undefined;
    var out: std.Io.Writer = .fixed(&buffer);
    try config.write(&out);
    try std.testing.expectEqualStrings(expected, out.buffered());

    var again = try Config.parse(gpa, out.buffered());
    defer again.deinit(gpa);
    var again_buffer: [1024]u8 = undefined;
    var again_out: std.Io.Writer = .fixed(&again_buffer);
    try again.write(&again_out);
    try std.testing.expectEqualStrings(out.buffered(), again_out.buffered());
}
```

Compare the whole output against the whole expected value. Use a `\\` multiline literal for any
output that spans lines. Don't check pieces of it.

## Keep optionals out of stored data

An optional is right for a function argument or result: it makes the caller handle the missing case
at that one call. A stored field is different. Give the value a state that means "nothing here",
such as an enum variant or a union tag. A stored optional puts a null check at every use and lets an
absent value travel through code that expects a value.

Don't:

```zig
const Event = enum { shop, trade };

const Run = struct {
    event: ?Event,
};

fn isChosen(run: *const Run) bool {
    return run.event != null;
}
```

Do:

```zig
const Event = enum { none, shop, trade };

const Run = struct {
    event: Event = .none,
};

fn isChosen(run: *const Run) bool {
    return run.event != .none;
}
```

## Store indices, not pointers

When you store many values of the same kind, keep them in a few flat lists and refer to them by
index. An index is smaller than a pointer or a slice. A list can grow without invalidating anything
that refers into it. And everything is freed by freeing a handful of lists, instead of walking a
tree of separate allocations.

Don't:

```zig
const List = std.ArrayList(Item);

const Item = struct {
    a: []const u8,
    b: []const u8,
    children: []const Child,
};

const Child = struct {
    a: []const u8,
};
```

Do:

```zig
const List = struct {
    items: std.ArrayList(Item),
    children: std.ArrayList(Child),
    /// Every string, each followed by a 0.
    strings: std.ArrayList(u8),

    fn string(list: *const List, index: StringIndex) []const u8 {
        const start = @backingInt(index);
        const end = std.mem.findScalarPos(u8, list.strings.items, start, 0) orelse list.strings.items.len;
        return list.strings.items[start..end];
    }
};

const Item = struct {
    a: StringIndex,
    b: StringIndex,
    children: ChildrenSlice,
};

const Child = struct {
    a: StringIndex,
};

/// Where a string starts in `List.strings`.
const StringIndex = enum(u32) { _ };

/// A run of `List.children`.
const ChildrenSlice = struct {
    offset: u32,
    len: u32,
};
```

Make indices and lengths `u32`, not `usize`. Half the size is most of what an index saves over a
pointer, and four billion is more than any one list holds. Convert with `@intCast` where a value is
stored, and use it as it is where it is read.

## Write into the caller's memory

A function that produces text or a list takes somewhere to put it: a `*std.Io.Writer`, or a
`*std.ArrayList(T)` plus the allocator. It does not return a newly allocated string or slice. The
caller can then write into memory it already has, such as a buffer it reuses, a file's writer or a
fixed stack buffer, instead of allocating and copying.

Don't:

```zig
fn describe(gpa: std.mem.Allocator, item: Item) ![]u8 {
    return std.fmt.allocPrint(gpa, "{s}: {d}", .{ item.name, item.count });
}
```

Do:

```zig
fn describe(item: Item, out: *std.Io.Writer) !void {
    try out.print("{s}: {d}", .{ item.name, item.count });
}
```

## Count down with saturating subtraction

A counter that can reach zero and be decremented again should count down with `-|=`, so it stops at
zero without a guard the reader has to check.

Don't:

```zig
if (steps > 0) steps -= 1;
```

Do:

```zig
steps -|= 1;
```

## Call methods on their receiver

When a function is a method of the value's type, call it through the value.

Don't: `T.method(t)`

Do: `t.method()`

## Name the receiver, not `self`

Give a method's first parameter a real name: the type's name in lowercase, or a short word for what
the value is. `self` says nothing about the value, and the name ends up in every line that uses it.

Don't:

```zig
pub fn deinit(self: *Pool, gpa: std.mem.Allocator) void {
    self.strings.deinit(gpa);
}
```

Do:

```zig
pub fn deinit(pool: *Pool, gpa: std.mem.Allocator) void {
    pool.strings.deinit(gpa);
}
```

## Writers

- Use `writeAll` when there is nothing to format, and `print` only when there is.
  Don't: `try out.print("done\n", .{});`
  Do: `try out.writeAll("done\n");`
- Don't `flush` in a `defer`. A `defer` can't return an error, so a flush that fails there is lost
  silently. Flush where the work ends, with `try`, so its failure reaches the caller.
  Don't: `defer out.flush() catch {};`
  Do: `try out.flush();` as the last step of the work.
