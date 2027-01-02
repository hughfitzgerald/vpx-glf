# Multiball Configuration

For a complete feature using locks, jackpots and requalification, see the [Multiball Walkthrough](guides/multiball.md).

The multiball configuration allows you to set up and customize multiball modes in your pinball machine. Multiball modes are special gameplay features where multiple balls are in play simultaneously, creating exciting and challenging gameplay.

## Configuration Options

### Basic Configuration
```vbscript
' Basic multiball configuration within a mode
With CreateGlfMode("mode_name", priority)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .Multiballs("multiball_name")
        .BallCount = 3                ' Number of balls in multiball
        .StartEvents = Array("event1") ' Events that trigger multiball start
        .StopEvents = Array("event2")  ' Events that trigger multiball stop
    End With
End With
```

### Advanced Configuration
```vbscript
' Advanced multiball configuration within a mode
With CreateGlfMode("mode_name", priority)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .Multiballs("multiball_name")
        ' Ball settings
        .BallCount = 3                ' Number of balls in multiball
        .BallCountType = "total"      ' "total" or "add" (Default: "total")
        .BallLocks = Array("lock_device") ' Physical devices to draw balls from
        
        ' Event settings
        .StartEvents = Array("event1", "event2") ' Events that trigger multiball start
        .StopEvents = Array("event3", "event4")  ' Events that trigger multiball stop
        .ResetEvents = Array("event5", "event6") ' Events that reset multiball
        .AddABallEvents = Array("event7", "event8") ' Events that add a ball to a running multiball
        .StartOrAddABallEvents = Array("event9") ' Events that start multiball, or add a ball if it is running
        
        ' Timing settings
        .ShootAgain = 10000           ' Time in milliseconds for shoot again (Default: 10000)
        .GracePeriod = 2000           ' Grace period in milliseconds after shoot again ends (Default: 0)
        .HurryUp = 5000               ' Time in milliseconds before hurry up warning (Default: 0)
        .AddABallShootAgain = 5000    ' Time in milliseconds for add a ball shoot again (Default: 5000)
        .AddABallGracePeriod = 1000   ' Grace period in milliseconds for add a ball (Default: 0)
        .RestartGracePeriod = 5000    ' Time in milliseconds to add a ball after dropping to one ball (Default: 0)
        .AddABallHurryUpTime = 2000   ' Time in milliseconds before add a ball hurry up warning (Default: 0)
        
        ' Debug settings
        .Debug = True                 ' Enable debug logging for this multiball
    End With
End With
```

## Property Descriptions

### Ball Settings
- `BallCount`: Number of balls in multiball (Default: 0)
- `BallCountType`: Type of ball count - "total" or "add" (Default: "total")
- `ReplaceBallsInPlay`: Also release one ball for each ball already in play, for multiballs that start while those balls are held (Default: False). The replaced balls are not added to the number of balls in play.
- `BallLocks`: Array of physical ball-device names to draw balls from, in order (Default: Empty Array)

At startup, `"total"` adds only the difference between `BallCount` and the current balls in play. `"add"` adds `BallCount` balls. Lock devices supply up to that amount; any shortage is served from the trough. Balls already reserved for other ejects are excluded, and surplus lock balls remain held.

Physical locks are shared between players; they are not the current player's lock-credit count. For example, if the moon holds two balls but player 2 starts a two-ball multiball with one ball already in play, only one moon ball releases. The other remains held. When multiball size depends on lock progress, configure `BallCount` from the current player's progress; the value is evaluated at startup.

### Event Control
- `StartEvents`: Array of event names that trigger multiball start (Default: Empty Array)
- `StopEvents`: Array of event names that end shoot again early. The balls stay in play and the multiball runs until one ball is left (Default: Empty Array)
- `ResetEvents`: Array of event names that end multiball without a `_ended` event, and disable it (Default: Empty Array)
- `AddABallEvents`: Array of event names that add a ball to multiball. They do nothing unless it is running (Default: Empty Array)
- `StartOrAddABallEvents`: Array of event names that start multiball, or add a ball if it is already running (Default: Empty Array)
- `EnableEvents`: Array of event names that enable multiball (Default: Empty Array)
- `DisableEvents`: Array of event names that keep multiball from starting. One that is already running carries on (Default: Empty Array)

### Timing Settings
- `ShootAgain`: Time in milliseconds for shoot again (Default: 10000)
- `GracePeriod`: Grace period in milliseconds after shoot again ends (Default: 0)
- `HurryUp` (or `HurryUpTime`): Time in milliseconds before hurry up warning (Default: 0)
- `RestartGracePeriod`: Time in milliseconds the multiball keeps running after it drops to one ball. Adding a ball in that time carries it on (Default: 0)
- `AddABallShootAgain`: Time in milliseconds for shoot again after a ball is added. It saves any ball, and has no effect while the shoot again of an earlier start or added ball is still running. Set it to 0 for none (Default: 5000)
- `AddABallGracePeriod`: Grace period in milliseconds for add a ball (Default: 0)
- `AddABallHurryUpTime`: Time in milliseconds before add a ball hurry up warning (Default: 0)

### Debug Settings
- `Debug`: Boolean to enable debug logging for this multiball (Default: False)

## Example Configurations

### Basic Multiball Example
```vbscript
' Basic multiball configuration within a mode
With CreateGlfMode("base", 10)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .Multiballs("basic_multiball")
        .BallCount = 3
        .StartEvents = Array("multiball_start")
        .StopEvents = Array("multiball_stop")
    End With
End With
```

### Advanced Multiball Example
```vbscript
' Advanced multiball configuration within a mode
With CreateGlfMode("multiball", 20)
    .StartEvents = Array("ball_started")
    .StopEvents = Array("ball_ended")
    
    With .Multiballs("jackpot_multiball")
        ' Ball settings
        .BallCount = 3
        .BallCountType = "total"
        .BallLocks = Array("lock_device")
        
        ' Event settings
        .StartEvents = Array("jackpot_ready")
        .StopEvents = Array("jackpot_collected", "ball_ended")
        .ResetEvents = Array("multiball_reset")
        .AddABallEvents = Array("extra_ball_awarded")
        
        ' Timing settings
        .ShootAgain = 15000
        .GracePeriod = 3000
        .HurryUp = 5000
        .AddABallShootAgain = 8000
        .AddABallGracePeriod = 2000
        .AddABallHurryUpTime = 3000
        
        ' Debug settings
        .Debug = True
    End With
End With
```

### A Ball for Every Shot
```vbscript
' Every hit on the kicker puts another ball in play, until a timer stops the mode
With CreateGlfMode("wizard", 1500)
    .StartEvents = Array("start_wizard")
    .StopEvents = Array("timer_wizard_complete")

    With .Multiballs("wizard_add")
        .StartOrAddABallEvents = Array("s_kicker_active{game.balls_in_play < 5}")
        .BallCount = 1
        .BallCountType = "add"
        .ShootAgain = 5000
        .AddABallShootAgain = 5000
    End With
End With
```

Multiball ends when one ball is left, and `StartOrAddABallEvents` starts it again. The condition keeps it from asking for more balls than the table has.

## Multiball States

These can be read in conditions as `device.multiballs.<name>.<value>`:

- `enabled`: Multiball is allowed to start
- `shoot_again`: Shoot again is active
- `grace_period`: The grace period has yet to start
- `hurry_up`: The hurry up has yet to start
- `balls_live_target`: Number of balls the multiball keeps in play during shoot again, 0 when it is not running
- `balls_added_live`: Number of balls the multiball has added

## Events

The multiball system generates several events that you can listen to:

- `{multiball_name}_started`: Triggered when multiball starts
- `{multiball_name}_ended`: Triggered when multiball ends
- `{multiball_name}_reset_event`: Triggered when multiball is reset
- `{multiball_name}_shoot_again`: Triggered when a ball is saved during shoot again
- `{multiball_name}_shoot_again_ended`: Triggered when shoot again ends
- `{multiball_name}_grace_period`: Triggered when grace period starts
- `{multiball_name}_hurry_up`: Triggered when hurry up warning starts
- `{multiball_name}_ball_lost`: Triggered when a ball is lost during multiball. A ball that a ball save or another multiball gives back does not count
- `{multiball_name}_restart_grace_period_started`: Triggered when one ball is left and `RestartGracePeriod` is set
- `{multiball_name}_restarted`: Triggered when a ball is added during that period
- `ball_save_{name}_timer_start`: Triggered when shoot again starts
- `ball_save_{name}_add_a_ball_timer_start`: Triggered when shoot again starts for an added ball

Replace `{multiball_name}` with your actual multiball name (prefixed with "multiball_" internally).

## Default Behavior

By default, multiballs are configured with:
- 0 balls
- "total" ball count type
- No ball lock device
- No start, stop, reset, or add a ball events
- 10000ms shoot again time
- 0ms grace period
- 0ms hurry up time
- 5000ms add a ball shoot again time
- 0ms add a ball grace period
- 0ms add a ball hurry up time
- Debug logging disabled

## Notes

- Multiballs are managed within the context of a mode
- The multiball system automatically handles ball tracking and shoot again
- Debug logging can be enabled to track multiball operations
- Multiballs can be configured to work with specific game modes or features
- The multiball system supports adding balls during gameplay
- Shoot again, grace period, and hurry up features can be customized
- Multiballs can be configured to eject balls from a ball lock device
