# Ball Save Configuration

The ball save configuration allows you to set up and customize ball saving mechanisms in your pinball machine. Ball saves are used to prevent players from losing balls too quickly and can be configured to work within specific game modes.

## Configuration Options

### Basic Configuration
```vbscript
' Basic ball save configuration within a mode
With CreateGlfMode("mode_name", priority)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .BallSaves("ball_save_name")
        .ActiveTime = 6000                ' Time in milliseconds the ball save is active
        .EnableEvents = Array("event1")   ' Events that enable the ball save
    End With
End With
```

### Advanced Configuration
```vbscript
' Advanced ball save configuration within a mode
With CreateGlfMode("mode_name", priority)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .BallSaves("ball_save_name")
        ' Timing settings
        .ActiveTime = 6000                ' Time in milliseconds the ball save is active
        .GracePeriod = 2000               ' Additional time after active time before disabling
        .HurryUpTime = 3000               ' Time before active time ends to enter hurry-up state
        
        ' Event settings
        .EnableEvents = Array("event1", "event2")           ' Events that enable the ball save
        .DisableEvents = Array("event3", "event4")          ' Events that disable the ball save
        .TimerStartEvents = Array("event5", "event6")       ' Events that start the ball save timer
        .EarlyBallSaveEvents = Array("event7")              ' Events that save a ball before it drains
        
        ' Ball save behavior
        .AutoLaunch = True                ' Whether to automatically launch the saved ball
        .BallsToSave = 2                  ' Number of balls to save before disabling, or -1 for no limit
        .OnlyLastBall = False             ' Whether to save only the last ball in play
        .EjectDelay = 3000                ' Time in milliseconds before a saved ball is given back
        
        ' Debug settings
        .Debug = True                     ' Enable debug logging for this ball save
    End With
End With
```

## Property Descriptions

### Timing Settings
- `ActiveTime`: Time in milliseconds the ball save is active (Default: Null)
- `GracePeriod`: Additional time after active time before disabling (Default: Null)
- `HurryUpTime`: Time before active time ends to enter hurry-up state (Default: Null)

### Event Control
- `EnableEvents`: Array of event names that will enable the ball save (Default: Empty Array)
- `DisableEvents`: Array of event names that will disable the ball save (Default: Empty Array, which disables it on `ball_will_end`)
- `TimerStartEvents`: Array of event names that will start the ball save timer (Default: Empty Array)
- `EarlyBallSaveEvents`: Array of event names that save a ball which is about to drain, usually the outlane switches (Default: Empty Array). See [Early ball save](#early-ball-save)
- `DelayedEjectEvents`: Array of event names that give back saved balls. When set, a saved ball waits until one of them is posted, or until the mode stops (Default: Empty Array)

All of these accept conditions, such as `s_left_outlane_active{device.ball_saves.new_ball.state != "grace_period"}`.

### Ball Save Behavior
- `AutoLaunch`: Boolean indicating whether to automatically launch the saved ball (Default: False)
- `BallsToSave`: Integer indicating the number of balls to save before disabling, or -1 for no limit (Default: 1)
- `OnlyLastBall`: Boolean indicating whether to save a ball only when it is the last one in play (Default: False)
- `EjectDelay`: Time in milliseconds between saving a ball and giving it back. Cannot be combined with `DelayedEjectEvents` (Default: not set, which means 1000 after a drain and no delay for an early save)

### Debug Settings
- `Debug`: Boolean to enable debug logging for this ball save (Default: False)

## Example Configurations

### Basic Ball Save Example
```vbscript
' Basic ball save configuration within a mode
With CreateGlfMode("base", 10)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .BallSaves("new_ball")
        .ActiveTime = 6000
        .EnableEvents = Array("new_ball_active")
    End With
End With
```

### Advanced Ball Save Example
```vbscript
' Advanced ball save configuration within a mode
With CreateGlfMode("multiball", 20)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .BallSaves("multiball_save")
        ' Timing settings
        .ActiveTime = 10000
        .GracePeriod = 3000
        .HurryUpTime = 2000
        
        ' Event settings
        .EnableEvents = Array("multiball_started")
        .DisableEvents = Array("multiball_ended")
        .TimerStartEvents = Array("multiball_ball_launched")
        
        ' Ball save behavior
        .AutoLaunch = True
        .BallsToSave = 3
        
        ' Debug settings
        .Debug = True
    End With
End With
```

### Early Ball Save Example
```vbscript
With .BallSaves("new_ball")
    .ActiveTime = 10000
    .GracePeriod = 2000
    .AutoLaunch = True
    .EnableEvents = Array("new_ball_active")
    .TimerStartEvents = Array("balldevice_plunger_ball_eject_success")
    .EarlyBallSaveEvents = Array("s_left_outlane_active", "s_right_outlane_active")
End With
```

## Early ball save

Normally a ball is saved when it reaches the drain. With `EarlyBallSaveEvents`, it is saved as soon as one of the events is posted, so the replacement can be on its way before the first ball has finished rolling down the outlane.

- The ball save must be enabled when the event is posted. An early save uses up one of `BallsToSave`.
- Two balls are on the table until the first one drains, but `glf_BIP` does not change. The next ball to drain is taken out of the count and does not end the ball, even if the ball save has ended or its mode has stopped by then.
- Each ball save makes one early save at a time. Until a ball drains, further early events are ignored.
- Use switches that a ball only reaches when it is lost. If a ball can come back from the outlane, for example off a kickback, the player keeps both balls in play and the first to drain is free. Use a condition to leave the early save out while the kickback is lit.
- Two ball saves that are enabled together and share an early event each give back a ball.

## Values

Conditions and dynamic values can read `device.ball_saves.<name>.<value>`:

| Value | Meaning |
| --- | --- |
| `enabled` | True while the ball save is enabled |
| `timer_started` | True once its timer has started |
| `state` | `disabled`, `enabled`, `hurry_up` or `grace_period` |
| `saves_remaining` | Balls it can still save; -1 when there is no limit, 0 when disabled |

If two modes each have a ball save of the same name, the name reads the one created first.

## Events

The ball save system generates several events that you can listen to:

- `{ball_save_name}_enabled`: Triggered when the ball save is enabled
- `{ball_save_name}_disabled`: Triggered when the ball save is disabled
- `{ball_save_name}_timer_start`: Triggered when the ball save timer starts
- `{ball_save_name}_grace_period`: Triggered when the ball save enters grace period
- `{ball_save_name}_hurry_up`: Triggered when the ball save enters hurry-up state
- `{ball_save_name}_saving_ball`: Triggered when a ball is being saved. `kwargs.balls` is the number of balls and `kwargs.early_save` is True for an early ball save

Replace `{ball_save_name}` with your actual ball save name (prefixed with "ball_save_" internally).

## Default Behavior

By default, ball saves are configured with:
- No active time, grace period, or hurry-up time
- No enable, disable, timer start, early ball save, or delayed eject events
- Disabled on `ball_will_end` when it has no disable events
- Auto launch disabled
- Balls to save set to 1
- Debug logging disabled

## Notes

- Ball saves are managed within the context of a mode
- The ball save system automatically handles ball draining and replacement
- Debug logging can be enabled to track ball save operations
- The system prevents multiple ball save operations from overlapping
- Ball saves can be configured to work with specific game modes or features
- The ball save timer can be started automatically or triggered by specific events
- Grace period and hurry-up states can be used to provide visual or audio cues to the player 