# Widget player

The widget player sends a named widget to the BCP media controller when an event occurs in an active mode. The widget must already exist in the media project. See [Displays and Godot](guides/displays.md) for connection setup.

## Show an overlay

The example table uses a `left_spinner` widget in `godot/GMCDisplay`:

```vbscript
With .WidgetPlayer()
    With .EventName("light_right_orbit")
        .Widget = "left_spinner"
        .Priority = 10
        .Expire = 4
    End With
End With
```

Place this inside a mode and post `light_right_orbit` while it is active. `Expire` is in seconds, unlike segment display player expiry, which is in milliseconds.

| Property | Default | Behavior |
| --- | --- | --- |
| `Widget` | Empty | Name of the media resource to play |
| `Priority` | 0 | Offset added to the mode's priority |
| `Expire` | Empty | Sent as null when omitted; otherwise passed to media playback |
| `Action` | `"play"` | Sent to the media controller. `"remove"` takes the widget away again |
| `Debug` | False | Player debug flag |

## Values of the event

The named values an event carries are sent with the widget, as they are with a slide, so its text can show them. For an event posted with `value`, a widget can show `RAMP (value)`. Objects, and the names `name`, `settings`, `context`, `calling_context` and `priority`, are left out. A widget played from a show gets no values.

## A media controller of your own

GLF calls `bcpController.PlayWidget(widget, context, calling_context, priority, expire, action, kwargs)`. A table that puts its own object in `bcpController` must accept all seven arguments; `action` and `kwargs` were added at the end. `kwargs` is a dictionary, or `Null` when there are no values.

## Current runtime limits

Playback requires `useBcp = True`. The position sent is always x=0, y=0. There are no widget-player position or token setters in this implementation.

Deactivation removes event listeners; it does not send an explicit widget-removal command. Give temporary overlays an expiry and verify media-side context cleanup.

Source: `scripts/src/commands/widget-player.vbs` and `scripts/src/bcp/bcp.vbs`. Example: `scripts/src/game/modes/inlaneshot.vbs` in the example table; Dark Chaos also uses widgets in its base and feature modes.
