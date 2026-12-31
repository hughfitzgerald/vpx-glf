'A profile state needs no show and a shot needs no light, and the built-in shows
'"on" and "flash" have a color.
'Covers fix/shot-without-show-or-lights and fix/show-default-color.
TB_Scenario "optional_shows"

Function Scenario_optional_shows(stage)
    Scenario_optional_shows = 0
    If stage = 0 Then
        If Not TB_Require("optional_shows") Then
            Scenario_optional_shows = TB_DONE
            Exit Function
        End If
    End If
    If stage < TB_PRELUDE_STEPS Then
        Scenario_optional_shows = TB_OneBallInPlay(stage)
        Exit Function
    End If
    Select Case stage - TB_PRELUDE_STEPS
        Case 0
            TB_True "the YAML export copes with a state without a show", InStr(GlfShotProfiles("tb_optional").ToYaml(), "name: lit") > 0
            TB_Watch "tb_shot_lamp_dark_hit"
            TB_Watch "tb_shot_no_lamp_dark_hit"
            TB_Watch "tb_shot_no_lamp_lit_hit"
            TB_Post "tb_start_opt"
            Scenario_optional_shows = 300
        Case 1
            TB_Eq "a state without a show is dark", TB_LampColor("tb_lamp_shot"), "000000"
            TB_Eq "the default profile flashes white", TB_LampColor("tb_lamp_flash"), "FFFFFF"
            TB_Post "tb_hit_lamp"
            TB_Post "tb_hit_no_lamp"
            TB_Post "tb_show_on"
            Scenario_optional_shows = 300
        Case 2
            TB_Eq "the next state has a show", TB_LampColor("tb_lamp_shot"), "FF0000"
            TB_Eq "the show on is white", TB_LampColor("tb_lamp_on"), "FFFFFF"
            TB_Eq "hit without a show", TB_Seen("tb_shot_lamp_dark_hit"), 1
            TB_Eq "hit without a light", TB_Seen("tb_shot_no_lamp_dark_hit"), 1
            TB_Post "tb_hit_no_lamp"
            TB_Post "tb_reset_lamp"
            Scenario_optional_shows = 600
        Case 3
            TB_Eq "back to the state without a show", TB_LampColor("tb_lamp_shot"), "000000"
            TB_Eq "flash: the dark half", TB_LampColor("tb_lamp_flash"), "000000"
            TB_Eq "a shot without a light keeps its state", TB_Seen("tb_shot_no_lamp_lit_hit"), 1
            TB_Post "tb_stop_opt"
            Scenario_optional_shows = 300
        Case 4
            TB_Eq "mode end: show off", TB_LampColor("tb_lamp_on"), "000000"
            TB_Eq "mode end: flash off", TB_LampColor("tb_lamp_flash"), "000000"
        Case Else
            Scenario_optional_shows = TB_DONE
    End Select
End Function
