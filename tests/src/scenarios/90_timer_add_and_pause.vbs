'The add action of a timer, and a pause for a set time that ends by itself.
'Covers fix/timer-add-and-pause.
Dim tb_clock_ticks : tb_clock_ticks = 0

TB_Scenario "timer_add_and_pause"

Function Scenario_timer_add_and_pause(stage)
    Scenario_timer_add_and_pause = 0
    If stage = 0 Then
        If Not TB_Require("timers") Then
            Scenario_timer_add_and_pause = TB_DONE
            Exit Function
        End If
    End If
    Select Case stage
        Case 0
            TB_Watch "timer_tb_clock_time_added"
            TB_Watch "timer_tb_clock_paused"
            TB_Watch "timer_tb_clock_started"
            TB_Post "tb_start_timers"
            Scenario_timer_add_and_pause = 300
        Case 1
            TB_Post "tb_clock_add"
            Scenario_timer_add_and_pause = 200
        Case 2
            TB_Eq "add", glf_timers("tb_clock").GetValue("ticks"), 6
            TB_Eq "time_added posted", TB_Seen("timer_tb_clock_time_added"), 1
            TB_Eq "with the ticks", TB_Kwarg("timer_tb_clock_time_added", "ticks"), 6
            TB_Post "tb_clock_start"
            Scenario_timer_add_and_pause = 350
        Case 3
            TB_True "ticking", glf_timers("tb_clock").GetValue("ticks") > 6
            TB_Post "tb_clock_pause"
            Scenario_timer_add_and_pause = 100
        Case 4
            TB_Eq "paused", TB_Seen("timer_tb_clock_paused"), 1
            tb_clock_ticks = glf_timers("tb_clock").GetValue("ticks")
            Scenario_timer_add_and_pause = 300
        Case 5
            TB_Eq "no ticks during the pause", glf_timers("tb_clock").GetValue("ticks"), tb_clock_ticks
            TB_Eq "not started again yet", TB_Seen("timer_tb_clock_started"), 1
            Scenario_timer_add_and_pause = 600
        Case 6
            TB_Eq "goes on by itself", TB_Seen("timer_tb_clock_started"), 2
            TB_True "ticking again", glf_timers("tb_clock").GetValue("ticks") > tb_clock_ticks + 1
            TB_Post "tb_clock_pause"
            Scenario_timer_add_and_pause = 100
        Case 7
            TB_Post "tb_clock_stop"
            Scenario_timer_add_and_pause = 700
        Case 8
            TB_Eq "a stop during the pause stays stopped", TB_Seen("timer_tb_clock_started"), 2
            TB_Post "tb_clock_add_many"
            Scenario_timer_add_and_pause = 200
        Case 9
            TB_Eq "add stops at the maximum", glf_timers("tb_clock").GetValue("ticks"), 50
            TB_Post "tb_clock_start"
            Scenario_timer_add_and_pause = 200
        Case 10
            TB_Post "tb_clock_pause"
            Scenario_timer_add_and_pause = 100
        Case 11
            TB_Post "tb_stop_timers"
            Scenario_timer_add_and_pause = 700
        Case 12
            TB_Eq "a mode that ends during the pause stays stopped", TB_Seen("timer_tb_clock_started"), 3
        Case Else
            Scenario_timer_add_and_pause = TB_DONE
    End Select
End Function
