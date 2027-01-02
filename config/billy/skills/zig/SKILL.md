---
name: zig
description: How to write Zig code. Read it before you write, change or review any Zig code or tests.
---

# Writing Zig

Read `std.md` in this skill's folder, then write the code and compile it. Look up only what the
compiler rejects. `std.sh find <name>` shows where a name is declared in the installed std, with its
doc comment and signature.

Before you finish:

1. If the project has a `build.zig`, run `zig build` and its test step instead of `zig test` on one
   file.
2. Run `zig fmt` on every file you change.
3. Run `std.sh deprecated` on them.
4. End your reply by suggesting an entry in `std.md` for each std name you had to look up and each
   compile error from a std name you got wrong: what to use and what not to. Also suggest changing
   any entry that is wrong for the installed `zig version`. Write none of it until the user agrees.
   With nothing to suggest, say nothing about `std.md`.

## Tests

Write one helper per kind of test. It takes the input and the expected output, sets everything up,
runs the code and checks that the result matches.

Run code that allocates under `std.testing.checkAllAllocationFailures`.

- The function it runs takes the allocator as its first parameter. The rest of the arguments are
  passed as a tuple.
- A failed allocation must come out as `error.OutOfMemory`. Write the output to a fixed buffer
  (`std.Io.Writer.fixed`) or an `std.ArrayList(u8)` taking the allocator under test, not to a
  `std.Io.Writer.Allocating`.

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

Test an expected error under `checkAllAllocationFailures` too: pass `error.OutOfMemory` on, compare
any other error with the expected one, and fail when the code succeeds:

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

When code both reads and writes a format, check in the test helper that what it writes reads back
as the same data. Pick cases at the corners of the format: an empty name wherever a name can appear
(a section header as well as a key), an empty value, a repeated name, text before the first header.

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

## Name std in full

Write `std.testing`, `std.mem`, `std.Io.Writer` and the rest in full. Do not alias the std
namespace or a part of it with a `const`.

Don't: `const testing = std.testing;`

Do: `try std.testing.expectEqualStrings(expected, actual);`

## Scope a union's tags to its union

Give the union's tag enum as `Tag` inside the union, and write the union as `union(Tag)`.

Don't:

```zig
const EventTag = enum { start, stop };

const Event = union(EventTag) {
    start: usize,
    stop: usize,
};
```

Do:

```zig
const Event = union(Tag) {
    start: usize,
    stop: usize,

    pub const Tag = enum { start, stop };
};
```

Then write `Event.Tag` at the use.

## Keep optionals out of stored data

Use an optional for a function argument or result. Give a stored field a state that means "nothing
here", such as an enum variant or a union tag.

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
index.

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

Make indices and lengths `u32`, not `usize`. Convert with `@intCast` where a value is stored, and
use it as it is where it is read.

## Write into the caller's memory

A function that produces text or a list takes somewhere to put it: a `*std.Io.Writer`, or a
`*std.ArrayList(T)` plus the allocator. It does not return a newly allocated string or slice.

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

Use `-|=` for a counter that can reach zero and be decremented again.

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
the value is.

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
- Don't `flush` in a `defer`. Flush where the work ends, with `try`.
  Don't: `defer out.flush() catch {};`
  Do: `try out.flush();` as the last step of the work.
