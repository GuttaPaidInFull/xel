# Shared functions

Small tools that work the same on the server and in the player's game.

## Waiting

[How waiting works](../../getting-started/scripting.md#waiting) is explained in the guide.

### thread

```luau
XEL.thread(fn: (...) -> (), ...: any)
```

Runs a function so that it may wait. Everything that isn't called by XEL needs it: a timer, an event or a
command of the platform, the top of your file. An error inside is written in the console.

**Parameters**

- `fn`: `function`. What to run
- `...`: `any`. Its arguments

**Example**

```lua
set_interval(60000, function()
	XEL.thread(function()
		XEL.wait(500)
		print("half a second later")
	end)
end)
```

### wait

```luau
XEL.wait(ms: number)
```

Waits a while. Only inside a thread.

**Parameters**

- `ms`: `number`. Thousandths of a second

**Example**

```lua
XEL.on("playerLoaded", function(player)
	XEL.wait(5000)
	print("five seconds later")
end)
```

### await

```luau
XEL.await(start: (resolve: (...any) -> ()) -> ()): ...any
```

Turns a function that calls back into one that waits.

**Parameters**

- `start`: `function`. Begins the work, and calls `resolve(...)` when it is done

**Returns**

- What `resolve` was given

**Example**

```lua
-- The platform's database, without callbacks. (Its own `db.all.await` doesn't work inside XEL's threads.)
local function db_all(sql, values)
	return XEL.await(function(resolve)
		db.all(sql, values, resolve)
	end)
end
```


## Language

### language

```luau
XEL.language(own: string?): string
```

The server's language, such as `"en"` or `"fr"`. On the server it is known once the core has answered: before
that it is `"en"`.

**Parameters**

- `own`: `string?`. The language your own config asks for, if it names one: it wins

**Example**

```lua
local words = { en = { hi = "Hello" }, fr = { hi = "Bonjour" } }

XEL.registerPlaceType("greeter", {
	-- A function: asked once the language is known.
	prompt = function()
		return (words[XEL.language()] or words.en).hi
	end,
}, function(player)
	player:notify((words[XEL.language()] or words.en).hi)
end)
```

## Numbers and text

### int

```luau
XEL.int(value: any, min: number?, max: number?): number?
```

A whole number within limits. For anything a player typed or sent.

**Parameters**

- `value`: `any`. A number, or text that holds one
- `min`: `number?`. The smallest allowed
- `max`: `number?`. The largest allowed

**Returns**

- The number, or `nil` if it isn't a whole one within the limits

**Example**

```lua
print(XEL.int("12", 1, 20), XEL.int("1.5"), XEL.int(99, 1, 20)) -- 12  nil  nil
```

### money

```luau
XEL.money(n: number): string
```

An amount as people read it, with the server's currency.

**Parameters**

- `n`: `number`. The amount

**Returns**

- Such as `"$1,234,567"`

**Example**

```lua
print(XEL.money(1234567))
```

### comma

```luau
XEL.comma(n: number): string
```

A number with commas.

**Parameters**

- `n`: `number`. The number. Decimals are cut off

**Returns**

- Such as `"1,234,567"`

**Example**

```lua
print(XEL.comma(1234567))
```

### trim

```luau
XEL.trim(text: string): string
```

A text without the spaces at both ends.

**Parameters**

- `text`: `string`. The text

**Returns**

- The text

**Example**

```lua
print("[" .. XEL.trim("  hello ") .. "]") -- [hello]
```

## Places and distance

### distance

```luau
XEL.distance(a: Point?, b: Point?): number
```

Metres between two points.

**Parameters**

- `a`: `point`. `{x, y, z}`. A place works
- `b`: `point`. The same

**Returns**

- The distance. Infinity (`math.huge`) if one of them is missing

**Example**

```lua
print(XEL.distance({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 0 })) -- 5
```

## Zones

Areas, and who goes in and out of them. [Zones](../zones.md) explains them, what a zone has, and how to use those that
staff draw. Here, one from coordinates.

Common to the three below:

- `name`: `string?`. For you: it comes back as `zone.name`
- `onEnter`: `function(player, zone)?`. Someone came in. In the player's game, `player` is `XEL.player`
- `onLeave`: `function(player, zone, why)?`. They went out: `why` is `"moved"`, `"left"` or `"removed"`

### zones.poly

```luau
XEL.zones.poly(def: { points: { Point }, bottom: number?, top: number?, name: string?, onEnter: any?, onLeave: any? }): (Zone?, string?)
```

A zone of any shape, from its corners.

**Parameters**

- `def`: `table`
  - `points`: 3 to 64 corners `{x, y, z}`, in order, all the way round, either way
  - `bottom`, `top`: heights. Without them, from 2 metres under the lowest corner to 4 over the highest. Corners may
    have no `z` if you give both

**Returns**

- The zone

**Reasons:** `invalid_zone`, `crossing_sides`

**Example**

```lua
local pier = XEL.zones.poly({
	points = { { x = 0, y = 0 }, { x = 40, y = 5 }, { x = 38, y = 20 }, { x = 2, y = 18 } },
	bottom = 0,
	top = 12,
})
print(pier ~= nil and pier:contains({ x = 20, y = 10, z = 3 })) -- true
```

### zones.box

```luau
XEL.zones.box(def: { from: Point, to: Point, bottom: number?, top: number?, name: string?, onEnter: any?, onLeave: any? }): (Zone?, string?)
```

A rectangle whose sides go north-south and east-west. For one at an angle, use `poly`.

**Parameters**

- `def`: `table`
  - `from`, `to`: two opposite corners
  - `bottom`, `top`: as for `poly`: the `z` of the corners aren't its floor and its top

**Returns**

- The zone, a `"poly"` of 4 corners

**Reasons:** `invalid_zone`, `crossing_sides` (it has no width)

**Example**

```lua
XEL.zones.box({
	from = { x = 0, y = 0, z = 10 },
	to = { x = 20, y = 30, z = 10 },
	onEnter = function(player, zone)
		print("in")
	end,
})
```

### zones.sphere

```luau
XEL.zones.sphere(def: { x: number, y: number, z: number, radius: number, name: string?, onEnter: any?, onLeave: any? }): (Zone?, string?)
```

Everything within `radius` metres of a point, above and below too.

**Parameters**

- `def`: `table`
  - `x`, `y`, `z`: its centre
  - `radius`: metres, 0.1 or more

**Returns**

- The zone

**Reasons:** `invalid_zone`

**Example**

```lua
local fire = XEL.zones.sphere({ x = 12, y = 40, z = 9, radius = 6 })
print(fire ~= nil and fire:contains({ x = 12, y = 44, z = 9 })) -- true
```

### zones.crosses

```luau
XEL.zones.crosses(points: { Point }, open: boolean?): boolean
```

Whether the sides through these corners cross, touch or turn back on themselves. `poly` refuses those.

**Parameters**

- `points`: `table`. The corners, in order
- `open`: `boolean?`. `true`: without the side from the last corner to the first, for a shape that isn't finished

**Returns**

- `true` if they do

**Example**

```lua
local bow = { { x = 0, y = 0 }, { x = 10, y = 10 }, { x = 10, y = 0 }, { x = 0, y = 10 } }
print(XEL.zones.crosses(bow)) -- true
```
