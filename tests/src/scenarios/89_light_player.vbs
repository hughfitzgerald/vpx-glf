'Light player events can carry a condition, and a light holds one color per
'light player: a later event replaces it and "stop" removes it.
'Covers fix/light-player-conditions-and-overlap.
TB_Scenario "light_player"

Function Scenario_light_player(stage)
    Scenario_light_player = 0
    If stage = 0 Then
        If Not TB_Require("lights") Then
            Scenario_light_player = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_light_player = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_Post "tb_start_lamps_low"
            TB_Post "tb_start_lamps"
            Scenario_light_player = 300
        Case 1
            TB_Eq "lit by the lower mode", TB_LampColor("tb_lamp_a"), "0000FF"
            TB_Post "tb_lamp_red"
            Scenario_light_player = 200
        Case 2
            TB_Eq "an event sets the light", TB_LampColor("tb_lamp_a"), "FF0000"
            TB_Post "tb_lamp_blue"
            Scenario_light_player = 200
        Case 3
            'The color below is the same blue
            TB_Eq "another event replaces it", TB_LampColor("tb_lamp_a"), "0000FF"
            TB_Post "tb_lamp_red"
            Scenario_light_player = 200
        Case 4
            TB_Eq "and back", TB_LampColor("tb_lamp_a"), "FF0000"
            TB_Post "tb_lamp_stop"
            Scenario_light_player = 200
        Case 5
            TB_Eq "stop shows what the lower mode has set", TB_LampColor("tb_lamp_a"), "0000FF"
            TB_Post "tb_lamp_red"
            TB_Post "tb_stop_lamps_low"
            Scenario_light_player = 300
        Case 6
            TB_Eq "the lower mode ends", TB_LampColor("tb_lamp_a"), "FF0000"
            TB_Post "tb_lamp_bank_green"
            Scenario_light_player = 200
        Case 7
            TB_Eq "a tag replaces it too", TB_LampColor("tb_lamp_a"), "00FF00"
            TB_Eq "the other light of the tag", TB_LampColor("tb_lamp_b"), "00FF00"
            TB_Post "tb_lamp_stop"
            Scenario_light_player = 200
        Case 8
            TB_Eq "stop: no older color comes back", TB_LampColor("tb_lamp_a"), "000000"
            TB_Eq "stop leaves the other light alone", TB_LampColor("tb_lamp_b"), "00FF00"
            TB_Watch "tb_lamp_queue"
            DispatchQueuePinEvent "tb_lamp_queue", Null
            Scenario_light_player = 200
        Case 9
            TB_Eq "a queue event sets a light", TB_LampColor("tb_lamp_b"), "FF0000"
            TB_Eq "the queue event goes on", TB_Seen("tb_lamp_queue"), 1
            TB_Post "tb_lamp_cond"
            Scenario_light_player = 200
        Case 10
            TB_Eq "no condition is true", TB_LampColor("tb_lamp_c"), "000000"
            SetPlayerState "tb_lamp_go", 1
            TB_Post "tb_lamp_cond"
            Scenario_light_player = 200
        Case 11
            TB_Eq "the first condition is true", TB_LampColor("tb_lamp_c"), "FF0000"
            SetPlayerState "tb_lamp_go", 2
            TB_Post "tb_lamp_cond"
            Scenario_light_player = 200
        Case 12
            TB_Eq "the second condition is true", TB_LampColor("tb_lamp_c"), "00FF00"
            SetPlayerState "tb_lamp_go", 0
            TB_Post "tb_lamp_cond"
            Scenario_light_player = 200
        Case 13
            TB_Eq "nothing changes when none is true", TB_LampColor("tb_lamp_c"), "00FF00"
            TB_Post "tb_lamp_red"
            TB_Post "tb_lamp_blue"
            TB_Post "tb_stop_lamps"
            Scenario_light_player = 300
        Case 14
            TB_Eq "mode end: lamp a is off", TB_LampColor("tb_lamp_a"), "000000"
            TB_Eq "mode end: lamp b is off", TB_LampColor("tb_lamp_b"), "000000"
            TB_Eq "mode end: lamp c is off", TB_LampColor("tb_lamp_c"), "000000"
        Case Else
            Scenario_light_player = TB_DONE
    End Select
End Function
