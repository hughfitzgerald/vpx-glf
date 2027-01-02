'StartOrAddABallEvents starts a multiball, adds balls to it, and starts it again after it has
'dropped to one ball. Losing the last ball to a ball save does not end it a second time.
TB_Scenario "multiball_start_or_add"

Function Scenario_multiball_start_or_add(stage)
    Scenario_multiball_start_or_add = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_start_or_add = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_start_or_add = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "multiball_mb_soa_started"
            TB_Watch "multiball_mb_soa_ended"
            TB_Watch "ball_will_end"
            TB_Post "tb_enable_mb_soa"
            Scenario_multiball_start_or_add = 300
        Case 1
            TB_Post "tb_soa_hit"
            TB_WaitUntil "first hit starts it", "TB_PenCount() = 2", 8000
        Case 2
            Scenario_multiball_start_or_add = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_CheckCounts "after the first hit", 2
            TB_Eq "it started", TB_Seen("multiball_mb_soa_started"), 1
            TB_Post "tb_soa_hit"
            TB_WaitUntil "second hit adds a ball", "TB_PenCount() = 3", 8000
        Case 4
            Scenario_multiball_start_or_add = TB_EJECT_TIMEOUT + 400
        Case 5
            TB_CheckCounts "after the second hit", 3
            TB_Eq "it did not start again", TB_Seen("multiball_mb_soa_started"), 1
            TB_DrainBall
            Scenario_multiball_start_or_add = 3000
        Case 6
            TB_CheckCounts "one drained", 2
            TB_Eq "still running", TB_Seen("multiball_mb_soa_ended"), 0
            TB_DrainBall
            Scenario_multiball_start_or_add = 3000
        Case 7
            TB_CheckCounts "down to one ball", 1
            TB_Eq "it ended", TB_Seen("multiball_mb_soa_ended"), 1
            TB_Post "tb_soa_hit"
            TB_WaitUntil "the next hit starts it again", "TB_PenCount() = 2", 8000
        Case 8
            Scenario_multiball_start_or_add = TB_EJECT_TIMEOUT + 400
        Case 9
            TB_CheckCounts "running again", 2
            TB_Eq "second start", TB_Seen("multiball_mb_soa_started"), 2
            TB_DrainBall
            Scenario_multiball_start_or_add = 3000
        Case 10
            TB_Eq "it ended again", TB_Seen("multiball_mb_soa_ended"), 2
            TB_DrainBall
            TB_WaitUntil "the last ball is saved", "TB_PenCount() = 1", 8000
        Case 11
            Scenario_multiball_start_or_add = TB_EJECT_TIMEOUT + 400
        Case 12
            TB_CheckCounts "last ball back in play", 1
            TB_Eq "no more endings", TB_Seen("multiball_mb_soa_ended"), 2
            TB_Eq "the ball did not end", TB_Seen("ball_will_end"), 0
            TB_Post "tb_soa_hit"
            TB_Post "tb_soa_hit"
            TB_Post "tb_soa_hit"
            TB_Post "tb_soa_hit"
            TB_Post "tb_soa_hit"
            TB_Post "tb_soa_hit"
            TB_WaitUntil "six quick hits put all five balls in play", "TB_PenCount() = 5", 15000
        Case 13
            Scenario_multiball_start_or_add = TB_EJECT_TIMEOUT + 400
        Case 14
            TB_CheckCounts "the condition stops at five", 5
            TB_Post "tb_disable_mb_soa"
            Scenario_multiball_start_or_add = 500
        Case 15
            TB_DrainBall
            Scenario_multiball_start_or_add = 3000
        Case 16
            TB_Post "tb_soa_hit"
            Scenario_multiball_start_or_add = 3000
        Case 17
            TB_CheckCounts "hits do nothing once the mode is over", 4
            TB_True "the MPF export has the start-or-add events", InStr(glf_multiballs("mb_soa").ToYaml(), "    start_or_add_a_ball_events: tb_soa_hit{game.balls_in_play < 5}" & vbCrLf) > 0
            TB_True "and the added ball's shoot again", InStr(glf_multiballs("mb_soa").ToYaml(), "    add_a_ball_shoot_again: 0" & vbCrLf) > 0
        Case Else
            Scenario_multiball_start_or_add = TB_DONE
    End Select
End Function

'Adding a ball starts a shoot again of its own, with its hurry up and grace period.
'Before feat/multiball-mpf-parity AddABallShootAgain had no effect.
TB_Scenario "multiball_add_a_ball_shoot_again"

Function Scenario_multiball_add_a_ball_shoot_again(stage)
    Scenario_multiball_add_a_ball_shoot_again = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_add_a_ball_shoot_again = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_add_a_ball_shoot_again = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "multiball_mb_add_shoot_again"
            TB_Watch "multiball_mb_add_hurry_up"
            TB_Watch "multiball_mb_add_grace_period"
            TB_Watch "ball_save_mb_add_timer_start"
            TB_Watch "ball_save_mb_add_add_a_ball_timer_start"
            TB_Post "tb_enable_mb_add"
            Scenario_multiball_add_a_ball_shoot_again = 300
        Case 1
            TB_Post "tb_start_mb_add"
            TB_WaitUntil "two balls are in play", "TB_PenCount() = 2", 8000
        Case 2
            Scenario_multiball_add_a_ball_shoot_again = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_CheckCounts "multiball", 2
            TB_Eq "no shoot again at the start", glf_multiballs("mb_add").GetValue("shoot_again"), False
            TB_Post "tb_mb_add_ball"
            TB_WaitUntil "third ball is in play", "TB_PenCount() = 3", 8000
        Case 4
            TB_Eq "its timer started", TB_Seen("ball_save_mb_add_add_a_ball_timer_start"), 1
            TB_Eq "and only that one", TB_Seen("ball_save_mb_add_timer_start"), 0
            TB_Eq "shoot again is on", glf_multiballs("mb_add").GetValue("shoot_again"), True
            TB_Eq "target is three", glf_multiballs("mb_add").GetValue("balls_live_target"), 3
            TB_DrainBall
            TB_WaitUntil "a drained ball comes back", "TB_PenCount() = 3", 8000
        Case 5
            TB_Eq "one ball saved", TB_Seen("multiball_mb_add_shoot_again"), 1
            TB_WaitUntil "shoot again ends", "glf_multiballs(""mb_add"").GetValue(""shoot_again"") = False", 12000
        Case 6
            TB_Eq "hurry up", TB_Seen("multiball_mb_add_hurry_up"), 1
            TB_Eq "grace period", TB_Seen("multiball_mb_add_grace_period"), 1
            Scenario_multiball_add_a_ball_shoot_again = TB_EJECT_TIMEOUT + 400
        Case 7
            TB_CheckCounts "three balls", 3
            TB_DrainBall
            Scenario_multiball_add_a_ball_shoot_again = 3000
        Case 8
            TB_Eq "no ball saved afterwards", TB_Seen("multiball_mb_add_shoot_again"), 1
            TB_CheckCounts "two balls left", 2
        Case Else
            Scenario_multiball_add_a_ball_shoot_again = TB_DONE
    End Select
End Function

'With RestartGracePeriod a multiball waits at one ball. Adding a ball carries it on, and
'without one it ends when the time is up.
TB_Scenario "multiball_restart_grace_period"

Function Scenario_multiball_restart_grace_period(stage)
    Scenario_multiball_restart_grace_period = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_restart_grace_period = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_restart_grace_period = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "multiball_mb_add_ended"
            TB_Watch "multiball_mb_add_restarted"
            TB_Watch "multiball_mb_add_restart_grace_period_started"
            TB_Post "tb_enable_mb_add"
            Scenario_multiball_restart_grace_period = 300
        Case 1
            TB_Post "tb_start_mb_add"
            TB_WaitUntil "two balls are in play", "TB_PenCount() = 2", 8000
        Case 2
            Scenario_multiball_restart_grace_period = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_DrainBall
            Scenario_multiball_restart_grace_period = 1000
        Case 4
            TB_Eq "waiting", TB_Seen("multiball_mb_add_restart_grace_period_started"), 1
            TB_Eq "not over", TB_Seen("multiball_mb_add_ended"), 0
            TB_Post "tb_mb_add_ball"
            TB_WaitUntil "a ball is added", "TB_PenCount() = 2", 8000
        Case 5
            TB_Eq "carried on", TB_Seen("multiball_mb_add_restarted"), 1
            Scenario_multiball_restart_grace_period = 14000
        Case 6
            TB_CheckCounts "two balls", 2
            TB_Eq "still not over", TB_Seen("multiball_mb_add_ended"), 0
            TB_DrainBall
            Scenario_multiball_restart_grace_period = 4000
        Case 7
            TB_Eq "waiting again", TB_Seen("multiball_mb_add_restart_grace_period_started"), 2
            TB_Eq "not over yet", TB_Seen("multiball_mb_add_ended"), 0
            Scenario_multiball_restart_grace_period = 2000
        Case 8
            TB_Eq "over", TB_Seen("multiball_mb_add_ended"), 1
            TB_Post "tb_mb_add_ball"
            Scenario_multiball_restart_grace_period = 3000
        Case 9
            TB_CheckCounts "adding a ball does nothing now", 1
        Case Else
            Scenario_multiball_restart_grace_period = TB_DONE
    End Select
End Function

'A ball that a ball save gives back is not lost to the multiball.
'Before feat/multiball-mpf-parity the multiball ended with two balls still in play.
TB_Scenario "multiball_ball_save_keeps_it"

Function Scenario_multiball_ball_save_keeps_it(stage)
    Scenario_multiball_ball_save_keeps_it = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_ball_save_keeps_it = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_ball_save_keeps_it = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "multiball_mb_add_ended"
            TB_Watch "multiball_mb_add_ball_lost"
            TB_Watch "multiball_mb_add_restart_grace_period_started"
            TB_Watch "ball_save_add_any_saving_ball"
            TB_Post "tb_enable_mb_add"
            Scenario_multiball_ball_save_keeps_it = 300
        Case 1
            TB_Post "tb_start_mb_add"
            TB_WaitUntil "two balls are in play", "TB_PenCount() = 2", 8000
        Case 2
            Scenario_multiball_ball_save_keeps_it = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Post "tb_mb_add_save"
            Scenario_multiball_ball_save_keeps_it = 300
        Case 4
            TB_DrainBall
            TB_WaitUntil "the ball save takes the ball", "TB_Seen(""ball_save_add_any_saving_ball"") = 1", 2000
        Case 5
            TB_WaitUntil "it comes back", "TB_PenCount() = 2", 8000
        Case 6
            Scenario_multiball_ball_save_keeps_it = TB_EJECT_TIMEOUT + 400
        Case 7
            TB_CheckCounts "two balls", 2
            TB_Eq "no ball was lost", TB_Seen("multiball_mb_add_ball_lost"), 0
            TB_Eq "nothing to wait for", TB_Seen("multiball_mb_add_restart_grace_period_started"), 0
            TB_Eq "still running", glf_multiballs("mb_add").GetValue("balls_live_target"), 2
            Scenario_multiball_ball_save_keeps_it = 6000
        Case 8
            TB_Eq "not over", TB_Seen("multiball_mb_add_ended"), 0
        Case Else
            Scenario_multiball_ball_save_keeps_it = TB_DONE
    End Select
End Function

'DisableEvents keeps a multiball from starting, but one that is running carries on.
TB_Scenario "multiball_disable_while_running"

Function Scenario_multiball_disable_while_running(stage)
    Scenario_multiball_disable_while_running = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_disable_while_running = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_disable_while_running = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "multiball_mb_add_started"
            TB_Watch "multiball_mb_add_ended"
            TB_Post "tb_enable_mb_add"
            Scenario_multiball_disable_while_running = 300
        Case 1
            TB_Post "tb_mb_add_off"
            Scenario_multiball_disable_while_running = 300
        Case 2
            TB_Post "tb_start_mb_add"
            Scenario_multiball_disable_while_running = 3000
        Case 3
            TB_Eq "disabled, so it does not start", TB_Seen("multiball_mb_add_started"), 0
            TB_Post "tb_mb_add_on"
            Scenario_multiball_disable_while_running = 300
        Case 4
            TB_Post "tb_start_mb_add"
            TB_WaitUntil "two balls are in play", "TB_PenCount() = 2", 8000
        Case 5
            Scenario_multiball_disable_while_running = TB_EJECT_TIMEOUT + 400
        Case 6
            TB_Post "tb_mb_add_off"
            Scenario_multiball_disable_while_running = 300
        Case 7
            TB_Eq "disabled", glf_multiballs("mb_add").GetValue("enabled"), False
            TB_Eq "still running", glf_multiballs("mb_add").GetValue("balls_live_target"), 2
            TB_Post "tb_mb_add_ball"
            TB_WaitUntil "a ball can still be added", "TB_PenCount() = 3", 8000
        Case 8
            Scenario_multiball_disable_while_running = 11000
        Case 9
            TB_DrainBall
            Scenario_multiball_disable_while_running = 300
        Case 10
            TB_DrainBall
            Scenario_multiball_disable_while_running = 7000
        Case 11
            TB_Eq "it still says when it ends", TB_Seen("multiball_mb_add_ended"), 1
            TB_CheckCounts "one ball left", 1
        Case Else
            Scenario_multiball_disable_while_running = TB_DONE
    End Select
End Function

'A "total" multiball that asks for fewer balls than are in play leaves the count alone.
TB_Scenario "multiball_total_below_balls_in_play"

Function Scenario_multiball_total_below_balls_in_play(stage)
    Scenario_multiball_total_below_balls_in_play = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_total_below_balls_in_play = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_total_below_balls_in_play = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Post "tb_enable_mb3"
            TB_Post "tb_enable_mb_sa"
            Scenario_multiball_total_below_balls_in_play = 300
        Case 1
            TB_Post "tb_start_mb3"
            TB_WaitUntil "three balls are in play", "TB_PenCount() = 3", 15000
        Case 2
            Scenario_multiball_total_below_balls_in_play = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_CheckCounts "three balls", 3
            TB_Post "tb_start_mb_sa"
            Scenario_multiball_total_below_balls_in_play = 3000
        Case 4
            TB_CheckCounts "still three balls", 3
        Case Else
            Scenario_multiball_total_below_balls_in_play = TB_DONE
    End Select
End Function

'ReplaceBallsInPlay releases a ball for the one a hold is keeping, without counting it.
TB_Scenario "multiball_replace_balls_in_play"

Function Scenario_multiball_replace_balls_in_play(stage)
    Scenario_multiball_replace_balls_in_play = 0
    If stage = 0 Then
        If Not TB_Require("multiball_add") Then
            Scenario_multiball_replace_balls_in_play = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_multiball_replace_balls_in_play = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Post "tb_start_hold"
            TB_Post "tb_enable_mb_replace"
            Scenario_multiball_replace_balls_in_play = 300
        Case 1
            TB_Shoot "scoop"
            Scenario_multiball_replace_balls_in_play = TB_EJECT_TIMEOUT + 400
        Case 2
            TB_Eq "the ball is held", TB_PenCount(), 0
            TB_Post "tb_start_mb_replace"
            TB_WaitUntil "two balls are loose", "TB_PenCount() = 2", 10000
        Case 3
            Scenario_multiball_replace_balls_in_play = TB_EJECT_TIMEOUT + 400
        Case 4
            TB_Eq "two balls count as in play", glf_BIP, 2
            TB_Eq "one is still held", TB_Dev("scoop").Count(), 1
        Case Else
            Scenario_multiball_replace_balls_in_play = TB_DONE
    End Select
End Function
