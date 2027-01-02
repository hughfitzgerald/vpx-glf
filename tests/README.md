# GLF test bed

An automated test table for GLF. It runs inside Visual Pinball, or without it
in about a second, and it has no playfield parts: the trough, the plunger lane and every ball device are script
objects. Balls go exactly where a test sends them, so nothing depends on
physics and a failed eject or an escaping ball can be produced on demand.

## Running it

```
cd scripts
npm install          # once
npm test
```

`npm test` builds `glf.vbs` from the branch you have checked out, assembles the
table in `tests/.work/glftest`, plays it in Visual Pinball and prints each
scenario as it finishes. It exits with an error if any scenario fails.

Visual Pinball is found through the `VPINBALL` environment variable, or at
`/Applications/VPinballX_BGFX.app/Contents/MacOS/VPinballX_BGFX`.

### Without Visual Pinball

```
npm run test:headless
```

This runs the same script in `glftest_host`, a small program built on
[libwinevbs](https://github.com/vpinball/libwinevbs), the VBScript engine
Visual Pinball standalone uses on macOS and Linux. Time is simulated, so the
whole suite takes a second or two and no window opens.

The first run fetches and builds libwinevbs into `tests/.work`, which needs
git, cmake, bison and a C compiler (`brew install cmake bison` on macOS;
`sudo apt install cmake bison build-essential` on Linux). Set `LIBWINEVBS_DIR`
to use a checkout you already have. Every option below works with it, for
example `npm run test:headless -- --only hold_basic`.

GitHub runs the headless suite on every push to a branch that contains the
test bed; see `.github/workflows/test-bed.yml`.

| Command | What it does |
| --- | --- |
| `npm test` | Run every scenario in Visual Pinball |
| `npm run test:headless` | Run every scenario without Visual Pinball |
| `npm run test:unit` | Run the ball device unit tests in `scripts/tests` (written upstream for `cscript` on Windows) in the same headless runner |
| `npm test -- --only hold_basic,smoke_game` | Run the named scenarios |
| `npm test -- --isolate` | Restart Visual Pinball for each scenario |
| `npm test -- --list` | List scenario names |
| `npm test -- --keep-open` | Leave Visual Pinball running afterwards |
| `npm test -- --glf path/to/glf.vbs` | Test an existing build instead of this checkout |
| `npm test -- --assemble` | Write the table folder and stop |

To show that a fix works, run the same scenario on two branches: it should fail
without the fix and pass with it.

If a run stops early, the player's own output, including any script errors,
is in `tests/.work/vpx-output.log`.

## How it is put together

| Path | Contents |
| --- | --- |
| `table/` | The table folder Visual Pinball loads: `Table1`, two timers and four empty GLF collections |
| `src/00_globals.vbs` | Globals GLF expects, and the test bed's timings |
| `src/10_virtual_table.vbs` | Balls, trough kickers, ball devices and the ball router |
| `src/20_config.vbs` | The GLF devices and modes under test |
| `src/30_runner.vbs` | The scenario runner, assertions and results file |
| `src/scenarios/` | One file per scenario, run in file-name order |
| `src/90_table.vbs` | Table events |
| `run-tests.js` | The launcher behind `npm test` |
| `headless/host.c` | `glftest_host`: embeds libwinevbs and supplies `gametime`, `Table1` and a print function |
| `headless/prelude.vbs` | Stand-ins for the other things Visual Pinball provides |

GLF sees an ordinary table. `swTrough1` to `swTrough5` and `Drain` are script
objects that answer the calls GLF makes on trough kickers. Ball device switches
are not table parts at all; the test bed posts their `_active` and `_inactive`
events itself. Each device's eject callback hands the ball to a router, which
delivers it to wherever the scenario has routed that device.

## Writing a scenario

A scenario is a function called once per stage. It returns the number of
milliseconds to wait before the next stage, or `TB_DONE` when it has finished.

```vbs
TB_Scenario "my_test"

Function Scenario_my_test(stage)
    Scenario_my_test = 0
    If stage < TB_PRELUDE_STEPS Then
        Scenario_my_test = TB_OneBallInPlay(stage)    'start a game and plunge
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Shoot "scoop"
            TB_WaitUntil "ball comes back", "TB_PenCount() = 1", 4000
        Case 1
            TB_CheckCounts "after the scoop", 1
        Case Else
            Scenario_my_test = TB_DONE
    End Select
End Function
```

Name the parameter `stage`, not `step`, and do not read a function's own name
inside the function. Both are legal in Microsoft's VBScript but not safe on
every engine Visual Pinball runs on.

### Making things happen

| Call | Effect |
| --- | --- |
| `TB_StartGame` | Press start |
| `TB_Plunge` | The player plunges the ball |
| `TB_Shoot "device"` | A ball in play goes into that device |
| `TB_DrainBall` | A ball in play drains |
| `TB_Escape "device"` | A ball leaves that device without GLF ejecting it |
| `TB_Post "event"` | Post a GLF event |
| `TB_Route "device", dest` | Where balls ejected from that device go from now on |
| `TB_RouteOnce "device", dest` | The same, for the next eject only |

Destinations are `"pen"` (back in play, the default), `"drain"`,
`"@other_device"`, `"self"` (the ball falls back in) and `"void"` (the ball is
never seen again).

### Checking results

| Call | Passes when |
| --- | --- |
| `TB_Eq label, actual, expected` | The two are equal |
| `TB_True label, condition` | The condition is True |
| `TB_CheckCounts label, n` | Every GLF ball device reports the balls physically in it, and `glf_BIP` is `n` |
| `TB_WaitUntil label, "expression", ms` | The expression becomes True within the time; otherwise the scenario ends as failed |
| `TB_Watch "event"` then `TB_Seen("event")` | Counts how often GLF posts an event |

Useful values: `TB_PenCount()`, `TB_TroughCount()`, `TB_Dev("device").Count()`,
`TB_Dev("device").EjectCount`, `glf_ball_devices("device").Balls`.

`TB_KnownIssueScenario "name", "reason"` registers a scenario for a bug that is
not fixed yet. It is reported, but does not fail the run.

## Devices and modes available to scenarios

| Device | Behaviour |
| --- | --- |
| `plunger` | Default device; manual plunge or auto-launch |
| `scoop` | One ball; ejects an unclaimed ball automatically |
| `saucer` | One ball; keeps an unclaimed ball until `tb_eject_saucer` |
| `lock` | Two balls on two switches |
| `passthru` | Ejects from its own switch-active event |
| `chain_a`, `chain_b` | `chain_a` uses `chain_b`'s switch as its eject target; eject with `tb_eject_chain_a` and `tb_eject_chain_b` |

| Mode | Start event | Contains |
| --- | --- | --- |
| `tb_hold` | `tb_start_hold` | One-ball hold on `scoop`; release with `tb_release_hold` |
| `tb_hold2` | `tb_start_hold2` | Two-ball hold on `lock`; release with `tb_release_hold2` |
| `tb_lock` | `tb_start_lock` | Two-ball multiball lock on `lock` |
| `tb_mb` | `tb_enable_mb` | Two-ball multiball fed from `lock`, then the trough; start it with `tb_start_mb` |
| `tb_mb_sa` | `tb_enable_mb_sa` | Two-ball multiball with a 20-second shoot-again window; start it with `tb_start_mb_sa` |
| `tb_mb3` | `tb_enable_mb3` | Three-ball multiball; start it with `tb_start_mb3` |
| `tb_tilt` | every ball | Tilts on the first warning; post `s_tilt_warning_active` |
| `tb_random` | `tb_start_random` | Random event players `tb_rnd_all`, `tb_rnd_cond`, `tb_rnd_diff`, `tb_rnd_one`, `tb_rnd_order` and `tb_rnd_fallback`, one per setting; each posts `<trigger>_a`, `_b` or `_c` |

Ball search is enabled but never starts on its own. A scenario starts one with
`glf_ballsearch.Start 1`.

### Features that only some GLF builds have

`src/21_config_features.vbs` configures the newer features, one block each. A block that fails because the build under test has no such setting is skipped, so the rest of the suite still runs against an older build. A scenario for one of these starts with `TB_Require("<feature>")`, which fails it straight away when the feature is missing.

| Feature | What is configured |
| --- | --- |
| `logic_blocks` | Mode `tb_logic` (start with `tb_start_logic`): accruals `acc` and `acc_keep`, sequences `seq` and `seq_gated` |
| `bonus` | The bonus mode, with short delays. It runs at the end of every ball in every scenario; with nothing to count it only posts the total |
| `game_players` | Up to three players, and mode `tb_ball_intro`, which holds the start of a ball for a player with `tb_intro` set |
| `credits` | The credits mode on free play. A scenario posts `enable_credit_play`; the runner posts `enable_free_play` and `credits_reset` after every scenario |
| `kickbacks` | Kickback `tb_kick` on switch `s_tb_kick`; enable with `tb_kick_on` |
| `carousel` | Modes `tb_carousel` and `tb_carousel_empty` |
| `attract` | The attract mode |
| `early_ball_save` | Modes `tb_bs_one`, `tb_bs_many`, `tb_bs_two`, `tb_bs_last`, `tb_bs_wait`, `tb_bs_delay` and `tb_bs_timed` (start with `tb_start_bs_one` and so on), each with one ball save. `TB_Outlane` rolls a ball in play over the outlane switch that makes an early save |
| `multiball_add` | Modes `tb_mb_soa`, `tb_mb_add` and `tb_mb_replace` (start with `tb_enable_mb_soa` and so on), each with one multiball |
| `lights` | Script lamps `tb_lamp_a`, `tb_lamp_b` (tag `tb_lamp_bank`) and `tb_lamp_c`, and modes `tb_lamps` and `tb_lamps_low` with a light player each. `TB_LampColor(name)` is the color a lamp shows |
| `timers` | Mode `tb_timers`: timer `tb_clock`, driven by `tb_clock_start`, `_stop`, `_add`, `_add_many` and `_pause` |
| `optional_shows` | Mode `tb_opt`: shots without a show or a light, the shot profile `default` and the show `on` |
| `widgets` | Mode `tb_widgets`: a widget shown by `tb_widget_show` and removed by `tb_widget_hide`. `TbMedia` stands in for the media controller |
| `match` | The match mode, with a short display time. `glf_match.ForceRoll` fixes the draw |

`TB_Kwarg(event, key)` returns one argument of the last watched event of that name.

## Limits

- The trough and devices are simulated, so this tests GLF's logic, not kicker
  geometry or physics.
- The headless runner uses the engine Visual Pinball standalone uses. On
  Windows, Visual Pinball uses Microsoft's VBScript engine, which can differ in
  small ways; `npm test` there is the final check.
- Scenarios share one Visual Pinball session by default. After each one the
  runner cancels the game and sends every ball home, but a bug can leave GLF in
  a state that affects later scenarios. The runner notes when that happens; use
  `--isolate` or `--only` to confirm a failure on its own.
