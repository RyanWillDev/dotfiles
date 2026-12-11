# Expression Patterns

## Pipeline Usage
- **Avoid over-using the pipe operator** - Claude tends to "fetishize pipes"
  - Use pipes for clear data transformations, not just to chain everything
  - Don't create pipelines just because you can

- **Prefer direct function wrapping over single-step pipes**
  - ✅ `NaiveDateTime.truncate(NaiveDateTime.utc_now(), :second)`
  - ❌ `NaiveDateTime.utc_now() |> NaiveDateTime.truncate(:second)`
  - A single pipe doesn't add clarity; direct wrapping is more concise

- **If piping, pipe from the start** — don't mix function-wrapping and piping in the same chain
  - ✅ `query |> Repo.all() |> Map.new(&{&1.key, &1})`
  - ❌ `Repo.all(query) |> Map.new(&{&1.key, &1})`
  - The first form makes the data flow uniform; the second hides the starting value inside a function call

- **DO NOT pipe into case statements**
  - ✅ Assign to variable, then use case
  - ❌ `results |> case do`

  ```elixir
  # GOOD: Assign then case
  result = compute_something(data)

  case result do
    {:ok, value} -> handle_success(value)
    {:error, reason} -> handle_error(reason)
  end

  # BAD: Piping into case
  compute_something(data)
  |> case do
    {:ok, value} -> handle_success(value)
    {:error, reason} -> handle_error(reason)
  end
  ```

## Expression Density
- **Break apart dense lines** — when a line packs too many operations together, extract intermediate steps by shadowing
  - ✅ Separate the transformation:
  ```elixir
  flags = flags |> Enum.flat_map(&expand_flag/1) |> MapSet.new()
  {positional, flags}
  ```
  - ❌ Everything on one line:
  ```elixir
  {positional, flags |> Enum.flat_map(&expand_flag/1) |> MapSet.new()}
  ```
  - Shadowing the variable is fine — it keeps each line doing one thing

## List Literals for Strings and Atoms
- **Use explicit list literals — never `~w()` sigils — when declaring lists of strings or atoms.** Readability over keystrokes; the user wants to see the actual quoted/atom values at the point of declaration.
  - ✅ Strings:
  ```elixir
  @allowed_statuses ["pending", "active", "archived"]
  ```
  - ✅ Atoms:
  ```elixir
  @required_fields [:name, :email]
  ```
  - ❌ Sigil form:
  ```elixir
  @required_fields ~w(name email)a
  @allowed_statuses ~w(pending active archived)
  ```
  - Applies to module attributes, function bodies, and anywhere else a literal list is constructed — including the common `cast(..., @required_fields ++ @optional_fields)` pattern.
  - Exception: nothing — even one- or two-element lists go through the literal form. Consistency matters more than the keystrokes saved on a short list.

## Map Construction
- **Use `Map.new/2` instead of `Enum.into/3`** when building maps from enumerables
  - ✅ `Map.new(list, fn {k, v} -> {k, v} end)`
  - ❌ `Enum.into(list, %{}, fn {k, v} -> {k, v} end)`
  - `Map.new/2` is more direct and communicates intent clearly

- **Use the capture shorthand for simple key-value map building**
  - ✅ `Map.new(users, &{&1.external_code, &1})`
  - ❌ `Map.new(users, fn u -> {u.external_code, u} end)`

## Building Unique Collections
- **Use `Enum.reduce` with `MapSet.new()` for single-pass unique collection building** instead of chaining `Enum.map |> Enum.reject |> Enum.uniq`
  - Single pass is more efficient and `MapSet` structurally expresses deduplication intent
  - Nil-handling can be consolidated inside the reduce body
  ```elixir
  # GOOD: Single pass, nil handling and deduplication in one step
  items
  |> Enum.reduce(MapSet.new(), fn item, acc ->
    value = get_in(item, [Access.key(:nested), Access.key(:field)])
    if value, do: MapSet.put(acc, value), else: acc
  end)
  |> MapSet.to_list()

  # BAD: Multiple passes over the collection
  items
  |> Enum.map(& &1.nested)
  |> Enum.reject(&is_nil/1)
  |> Enum.map(& &1.field)
  |> Enum.reject(&is_nil/1)
  |> Enum.uniq()
  ```

## Safe Nested Struct Access
- **Use `get_in` with `Access.key/1` for safe nil-tolerant nested struct access**
  - Short-circuits to `nil` at any level without requiring upstream `Enum.reject(&is_nil/1)`
  - ✅ `get_in(record, [Access.key(:association), Access.key(:field)])`
  - ❌ Chaining `record.association.field` after filtering nils with `Enum.reject`

- **Don't add defensive defaults at intermediate lookup steps** — `get_in` short-circuits to `nil` on any miss, so `|| %{}` or `Map.get/3` with an empty-map default are unnecessary. Handle `nil` once, at the point where it actually matters.
  ```elixir
  # GOOD: nil is handled once by the caller
  get_in(outer, [:inner_map, key, Access.key(:field)])

  # BAD: defensive default exists only to prevent a crash on the next lookup
  inner = outer[:inner_map] || %{}
  get_in(inner, [key, Access.key(:field)])
  ```

## Collection Pipeline Visibility
- **Keep `Enum` pipelines at the call site** — don't wrap them in single-use named functions
  - `Enum.filter |> Enum.map` already describes the transformation
  - ✅ Inline the pipeline where it's used
  - ❌ `defp extract_provider_ids(items), do: items |> Enum.filter(...) |> Enum.map(...)`

## `||` Priority Waterfall

When resolving a value through a sequence of fallback strategies, chain nil-returning helpers with `||` to express the priority order directly:

```elixir
from_cache(key) ||
  from_database(key) ||
  default_value
```

Each helper returns the resolved value or `nil` on a miss. The chain terminates at the first non-nil result, and the final term is the guaranteed fallback. This pairs naturally with naming helpers by their strategy rather than their return type — the call site reads as a prioritized list of approaches.

## Conditional Simplification
- **Omit explicit `else: nil`** in if/unless statements (nil is the default)
  - ✅ `if condition, do: value`
  - ❌ `if condition, do: value, else: nil`
  - Reduces noise when nil is the intended fallback

## Function Definition Format
- **Only use shorthand `def/defp func, do:` syntax when it fits on a single line**
  - If the formatter would wrap it to multiple lines, use `do`/`end` blocks instead
  - ✅ `defp get_label(nil), do: nil` - fits on one line
  - ❌ `defp format_error_message(%{input: input}, field) when input in [nil, ""], do: "#{field} is required"` - too long
  - ✅ Use multi-line format:
    ```elixir
    defp format_error_message(%{input: input}, field) when input in [nil, ""] do
      "#{field} is required"
    end
    ```
