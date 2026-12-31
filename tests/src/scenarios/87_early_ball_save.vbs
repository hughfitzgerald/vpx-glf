'An outlane switch sends the replacement ball before the lost ball drains. The lost ball
'is then ignored by the drain, and the ball after that ends the turn.
TB_Scenario "early_ball_save"

Function Scenario_early_ball_save(stage)
    Scenario_early_ball_save = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_early_ball_save = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_early_ball_save = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_one_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_one"
            Scenario_early_ball_save = 300
        Case 1
            TB_Outlane
            TB_WaitUntil "replacement is in play before the first ball drains", "TB_PenCount() = 2", 2000
        Case 2
            Scenario_early_ball_save = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Eq "one ball saved", TB_Seen("ball_save_one_saving_ball"), 1
            TB_Eq "it was an early save", TB_Kwarg("ball_save_one_saving_ball", "early_save"), True
            TB_Eq "ball save is used up", glf_ball_saves("one").GetValue("enabled"), False
            TB_CheckCounts "two balls out, one in play", 1
            Glf_BallAuditSnapshot
            TB_Eq "ball audit allows for the lost ball", glf_ball_audit_expected, 1
            TB_DrainBall
            Scenario_early_ball_save = 3000
        Case 4
            TB_Eq "ball did not end", TB_Seen("ball_will_end"), 0
            TB_Eq "no second replacement", TB_PenCount(), 1
            TB_CheckCounts "lost ball drained", 1
            TB_DrainBall
            TB_WaitUntil "last ball ends the ball", "TB_Seen(""ball_will_end"") = 1", 4000
        Case Else
            Scenario_early_ball_save = TB_DONE
    End Select
End Function

'With saves to spare, the lost ball is not saved again when it drains, a second outlane hit
'before then is ignored, and the save can be used early again afterwards.
TB_Scenario "early_ball_save_unlimited"

Function Scenario_early_ball_save_unlimited(stage)
    Scenario_early_ball_save_unlimited = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_early_ball_save_unlimited = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_early_ball_save_unlimited = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_many_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_many"
            Scenario_early_ball_save_unlimited = 300
        Case 1
            TB_Outlane
            Scenario_early_ball_save_unlimited = 200
        Case 2
            TB_Outlane
            TB_WaitUntil "replacement is in play", "TB_PenCount() = 2", 2000
        Case 3
            Scenario_early_ball_save_unlimited = 3000
        Case 4
            TB_Eq "second outlane hit did nothing", TB_Seen("ball_save_many_saving_ball"), 1
            TB_CheckCounts "two balls out", 1
            TB_DrainBall
            Scenario_early_ball_save_unlimited = 3000
        Case 5
            TB_Eq "lost ball was not saved twice", TB_Seen("ball_save_many_saving_ball"), 1
            TB_Eq "one ball left out", TB_PenCount(), 1
            TB_Outlane
            TB_WaitUntil "saved early a second time", "TB_PenCount() = 2", 2000
        Case 6
            Scenario_early_ball_save_unlimited = TB_EJECT_TIMEOUT + 400
        Case 7
            TB_DrainBall
            Scenario_early_ball_save_unlimited = 1000
        Case 8
            TB_DrainBall
            TB_WaitUntil "ordinary save still works", "TB_PenCount() = 1 And TB_Seen(""ball_save_many_saving_ball"") = 3", 5000
        Case 9
            Scenario_early_ball_save_unlimited = TB_EJECT_TIMEOUT + 400
        Case 10
            TB_Eq "that save was not early", TB_Kwarg("ball_save_many_saving_ball", "early_save"), False
            TB_Eq "ball did not end", TB_Seen("ball_will_end"), 0
            TB_CheckCounts "one ball in play", 1
        Case Else
            Scenario_early_ball_save_unlimited = TB_DONE
    End Select
End Function

'The lost ball is still ignored after the ball save's mode has stopped, and enabling the save
'again before it drains does not forget it.
TB_Scenario "early_ball_save_mode_stops"

Function Scenario_early_ball_save_mode_stops(stage)
    Scenario_early_ball_save_mode_stops = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_early_ball_save_mode_stops = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_early_ball_save_mode_stops = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_one_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_one"
            Scenario_early_ball_save_mode_stops = 300
        Case 1
            TB_Outlane
            TB_WaitUntil "replacement is in play", "TB_PenCount() = 2", 2000
        Case 2
            Scenario_early_ball_save_mode_stops = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Post "tb_bs_one_enable"
            Scenario_early_ball_save_mode_stops = 300
        Case 4
            TB_Post "tb_stop_bs_one"
            Scenario_early_ball_save_mode_stops = 300
        Case 5
            TB_DrainBall
            Scenario_early_ball_save_mode_stops = 2000
        Case 6
            TB_Eq "ball did not end", TB_Seen("ball_will_end"), 0
            TB_CheckCounts "one ball in play", 1
            TB_DrainBall
            TB_WaitUntil "last ball ends the ball", "TB_Seen(""ball_will_end"") = 1", 4000
        Case Else
            Scenario_early_ball_save_mode_stops = TB_DONE
    End Select
End Function

'The lost ball drains before the replacement has left the plunger lane.
TB_Scenario "early_ball_save_quick_drain"

Function Scenario_early_ball_save_quick_drain(stage)
    Scenario_early_ball_save_quick_drain = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_early_ball_save_quick_drain = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_early_ball_save_quick_drain = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_one_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_one"
            Scenario_early_ball_save_quick_drain = 300
        Case 1
            TB_Outlane
            TB_DrainBall
            TB_WaitUntil "replacement is in play", "TB_PenCount() = 1 And TB_TroughCount() = tnob - 1", 5000
        Case 2
            Scenario_early_ball_save_quick_drain = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Eq "ball did not end", TB_Seen("ball_will_end"), 0
            TB_CheckCounts "one ball in play", 1
            Scenario_early_ball_save_quick_drain = 3000
        Case 4
            TB_CheckCounts "no extra ball follows", 1
            TB_Eq "still one ball out", TB_PenCount(), 1
        Case Else
            Scenario_early_ball_save_quick_drain = TB_DONE
    End Select
End Function

'A tilt with a lost ball and its replacement both out waits for both, and the next ball starts
'with nothing left over from the early save.
TB_Scenario "early_ball_save_tilt"

Function Scenario_early_ball_save_tilt(stage)
    Scenario_early_ball_save_tilt = 0
    If stage = 0 Then
        If Not TB_Require("early_ball_save") Then
            Scenario_early_ball_save_tilt = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_early_ball_save_tilt = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Watch "ball_save_one_saving_ball"
            TB_Watch "ball_will_end"
            TB_Post "tb_start_bs_one"
            Scenario_early_ball_save_tilt = 300
        Case 1
            TB_Outlane
            TB_WaitUntil "replacement is in play", "TB_PenCount() = 2", 2000
        Case 2
            Scenario_early_ball_save_tilt = TB_EJECT_TIMEOUT + 400
        Case 3
            TB_Post "s_tilt_warning_active"
            TB_WaitUntil "game is tilted", "glf_gameTilted = True", 2000
        Case 4
            TB_DrainBall
            Scenario_early_ball_save_tilt = 1500
        Case 5
            TB_True "tilt waits for the second ball", glf_gameTilted
            TB_DrainBall
            TB_WaitUntil "next ball is served", "glf_gameTilted = False And TB_Dev(""plunger"").Count() = 1", 8000
        Case 6
            Scenario_early_ball_save_tilt = 400
        Case 7
            TB_Plunge
            TB_WaitUntil "next ball is in play", "TB_PenCount() = 1", 3000
        Case 8
            Scenario_early_ball_save_tilt = TB_EJECT_TIMEOUT + 400
        Case 9
            TB_CheckCounts "next ball", 1
            TB_Watch "ball_will_end"
            TB_DrainBall
            TB_WaitUntil "last ball ends the ball", "TB_Seen(""ball_will_end"") = 1", 4000
        Case Else
            Scenario_early_ball_save_tilt = TB_DONE
    End Select
End Function
