'A tilt while a saved ball is still in the trough: no ball is out, so the tilt clears by itself.
TB_Scenario "ball_save_tilt_before_release"

Function Scenario_ball_save_tilt_before_release(stage)
    Scenario_ball_save_tilt_before_release = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_tilt_before_release = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_tilt_before_release = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_wait_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_wait"
            Scenario_ball_save_tilt_before_release = 300
        Case 1
            TB_DrainBall
            TB_WaitUntil "ball is saved", "TB_Seen(""ball_save_wait_saving_ball"") = 1", 2000
        Case 2
            Scenario_ball_save_tilt_before_release = 1500
        Case 3
            TB_Eq "saved ball waits", TB_TroughCount(), tnob
            TB_Post "s_tilt_warning_active"
            TB_WaitUntil "tilt clears and the next ball is served", "glf_gameTilted = False And TB_Dev(""plunger"").Count() = 1", 8000
        Case 4
            Scenario_ball_save_tilt_before_release = 3000
        Case 5
            TB_CheckCounts "only the next ball is out", 1
        Case Else
            Scenario_ball_save_tilt_before_release = TB_DONE
    End Select
End Function

'Two balls that drain together are both given back.
'Before feat/ball-save-mpf-parity the second save replaced the first one's pending release and a
'ball was lost, leaving glf_BIP one too high.
TB_Scenario "ball_save_two_drains"

Function Scenario_ball_save_two_drains(stage)
    Scenario_ball_save_two_drains = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_two_drains = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_two_drains = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Post "tb_enable_mb3"
            Scenario_ball_save_two_drains = 300
        Case 1
            TB_Post "tb_start_mb3"
            TB_WaitUntil "three balls are in play", "TB_PenCount() = 3", 15000
        Case 2
            Scenario_ball_save_two_drains = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_CheckCounts "multiball", 3
            TB_Watch "ball_save_two_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_two"
            Scenario_ball_save_two_drains = 300
        Case 4
            TB_DrainBall
            TB_DrainBall
            TB_WaitUntil "both are given back", "TB_Seen(""ball_save_two_saving_ball"") = 2 And TB_PenCount() = 3", 15000
        Case 5
            Scenario_ball_save_two_drains = TB_EJECT_TIMEOUT + 400
        Case 6
            TB_CheckCounts "all three back in play", 3
            TB_Eq "ball save is used up", glf_ball_saves("two").GetValue("enabled"), False
        Case Else
            Scenario_ball_save_two_drains = TB_DONE
    End Select
End Function

'OnlyLastBall lets a multiball ball go and saves the last one.
TB_Scenario "ball_save_only_last_ball"

Function Scenario_ball_save_only_last_ball(stage)
    Scenario_ball_save_only_last_ball = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_only_last_ball = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_only_last_ball = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Post "tb_enable_mb"
            Scenario_ball_save_only_last_ball = 300
        Case 1
            TB_Post "tb_start_mb"
            TB_WaitUntil "two balls are in play", "TB_PenCount() = 2", 8000
        Case 2
            Scenario_ball_save_only_last_ball = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Watch "ball_save_last_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_last"
            Scenario_ball_save_only_last_ball = 300
        Case 4
            TB_DrainBall
            Scenario_ball_save_only_last_ball = 3000
        Case 5
            TB_Eq "first ball is not saved", TB_Seen("ball_save_last_saving_ball"), 0
            TB_CheckCounts "one ball left", 1
            TB_DrainBall
            TB_WaitUntil "last ball is saved", "TB_Seen(""ball_save_last_saving_ball"") = 1 And TB_PenCount() = 1", 6000
        Case 6
            Scenario_ball_save_only_last_ball = TB_EJECT_TIMEOUT + 400
        Case 7
            TB_CheckCounts "last ball given back", 1
        Case Else
            Scenario_ball_save_only_last_ball = TB_DONE
    End Select
End Function

'DelayedEjectEvents keeps a saved ball until the event, or until the mode stops.
TB_Scenario "ball_save_delayed_eject"

Function Scenario_ball_save_delayed_eject(stage)
    Scenario_ball_save_delayed_eject = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_delayed_eject = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_delayed_eject = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_wait_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_wait"
            Scenario_ball_save_delayed_eject = 300
        Case 1
            TB_DrainBall
            Scenario_ball_save_delayed_eject = 5000
        Case 2
            TB_Eq "ball was saved", TB_Seen("ball_save_wait_saving_ball"), 1
            TB_Eq "it waits in the trough", TB_TroughCount(), tnob
            TB_Post "tb_bs_wait_eject"
            TB_WaitUntil "event gives it back", "TB_PenCount() = 1", 3000
        Case 3
            Scenario_ball_save_delayed_eject = TB_EJECT_TIMEOUT + 400
        Case 4
            TB_DrainBall
            Scenario_ball_save_delayed_eject = 5000
        Case 5
            TB_Eq "next ball waits too", TB_TroughCount(), tnob
            TB_Post "tb_stop_bs_wait"
            TB_WaitUntil "mode stop gives it back", "TB_PenCount() = 1", 3000
        Case 6
            Scenario_ball_save_delayed_eject = TB_EJECT_TIMEOUT + 400
        Case 7
            TB_CheckCounts "one ball in play", 1
            TB_Eq "ball did not end", TB_Seen("ball_will_end"), 0
        Case Else
            Scenario_ball_save_delayed_eject = TB_DONE
    End Select
End Function

'EjectDelay holds a saved ball in the trough for that long.
TB_Scenario "ball_save_eject_delay"

Function Scenario_ball_save_eject_delay(stage)
    Scenario_ball_save_eject_delay = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_eject_delay = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_eject_delay = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_delay_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_delay"
            Scenario_ball_save_eject_delay = 300
        Case 1
            TB_DrainBall
            Scenario_ball_save_eject_delay = 3500
        Case 2
            TB_Eq "still in the trough after 3.4s", TB_TroughCount(), tnob
            TB_WaitUntil "given back", "TB_PenCount() = 1", 3000
        Case 3
            Scenario_ball_save_eject_delay = TB_EJECT_TIMEOUT + 400
        Case 4
            TB_CheckCounts "one ball in play", 1
        Case Else
            Scenario_ball_save_eject_delay = TB_DONE
    End Select
End Function

'A game cancelled while a saved ball is waiting does not send that ball out afterwards.
TB_Scenario "ball_save_game_cancel"

Function Scenario_ball_save_game_cancel(stage)
    Scenario_ball_save_game_cancel = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_game_cancel = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_game_cancel = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_delay_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_delay"
            Scenario_ball_save_game_cancel = 300
        Case 1
            TB_DrainBall
            Scenario_ball_save_game_cancel = 1500
        Case 2
            TB_Post "glf_game_cancel"
            Scenario_ball_save_game_cancel = 6000
        Case 3
            TB_Eq "game is over", glf_gameStarted, False
            TB_Eq "every ball is in the trough", TB_TroughCount(), tnob
        Case Else
            Scenario_ball_save_game_cancel = TB_DONE
    End Select
End Function

'The values a condition can read, the disabled event, a condition on the timer start event, and
'a save with no DisableEvents ending with the ball.
TB_Scenario "ball_save_states"

Function Scenario_ball_save_states(stage)
    Scenario_ball_save_states = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_ball_save_states = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_ball_save_states = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_timed_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_timed"
            Scenario_ball_save_states = 300
            TB_Watch "ball_save_timed_disabled"
            TB_Watch "ball_save_timed_timer_start"
            SetPlayerState "tb_bs_go", 0
        Case 1
            TB_Eq "enabled", glf_ball_saves("timed").GetValue("state"), "enabled"
            TB_Eq "one save remaining", glf_ball_saves("timed").GetValue("saves_remaining"), 1
            TB_Post "tb_bs_timer"
            Scenario_ball_save_states = 300
        Case 2
            TB_Eq "condition holds the timer back", TB_Seen("ball_save_timed_timer_start"), 0
            SetPlayerState "tb_bs_go", 1
            TB_Post "tb_bs_timer"
            Scenario_ball_save_states = 500
        Case 3
            TB_Eq "timer started", glf_ball_saves("timed").GetValue("timer_started"), True
            Scenario_ball_save_states = 1000
        Case 4
            TB_Eq "hurry up", glf_ball_saves("timed").GetValue("state"), "hurry_up"
            Scenario_ball_save_states = 1000
        Case 5
            TB_Eq "grace period", glf_ball_saves("timed").GetValue("state"), "grace_period"
            Scenario_ball_save_states = 1000
        Case 6
            TB_Eq "disabled", glf_ball_saves("timed").GetValue("state"), "disabled"
            TB_Eq "disabled event posted once", TB_Seen("ball_save_timed_disabled"), 1
            TB_Eq "no saves remaining", glf_ball_saves("timed").GetValue("saves_remaining"), 0
            TB_Post "tb_stop_bs_timed"
            Scenario_ball_save_states = 200
        Case 7
            TB_Post "tb_start_bs_timed"
            Scenario_ball_save_states = 300
        Case 8
            TB_Eq "enabled again", glf_ball_saves("timed").GetValue("enabled"), True
            TB_Post "ball_will_end"
            Scenario_ball_save_states = 300
        Case 9
            TB_Eq "ends with the ball", glf_ball_saves("timed").GetValue("enabled"), False
        Case Else
            Scenario_ball_save_states = TB_DONE
    End Select
End Function
