'Sound player events_when_stopped are posted only when a playing sound stops.
'A stop for a sound that is not playing posts nothing, and when a mode stops
'only the items whose sounds were playing post their events.
'Covers fix/sound-player-stopped-events.
TB_Scenario "sound_player_stopped"

Function Scenario_sound_player_stopped(stage)
    Scenario_sound_player_stopped = 0
    Select Case stage
        Case 0
            If Not TB_Require("sounds") Then
                Scenario_sound_player_stopped = TB_DONE
                Exit Function
            End If
            TB_Watch "tb_snd_a_stopped"
            TB_Watch "tb_snd_b_stopped"
            TB_Watch "tb_snd_stop_a_done"
            TB_Watch "tb_snd_stop_b_done"
            TB_Post "tb_start_sounds"
            Scenario_sound_player_stopped = 300
        Case 1
            TB_Post "tb_snd_play_a"
            TB_Post "tb_snd_stop_b"
            TB_WaitUntil "play and stop dispatched", "glf_dispatch_await.Count = 0", 5000
        Case 2
            TB_Eq "stop for a sound that is not playing: nothing posted", TB_Seen("tb_snd_stop_b_done"), 0
            TB_Eq "playing sound: not stopped yet", TB_Seen("tb_snd_a_stopped"), 0
            TB_Post "tb_snd_stop_a"
            TB_WaitUntil "stop dispatched", "glf_dispatch_await.Count = 0", 5000
        Case 3
            TB_Eq "stop for a playing sound: the stop's events posted", TB_Seen("tb_snd_stop_a_done"), 1
            TB_Post "tb_snd_play_a"
            TB_WaitUntil "play dispatched", "glf_dispatch_await.Count = 0", 5000
        Case 4
            TB_Post "tb_stop_sounds"
            TB_WaitUntil "mode stopped", "glf_dispatch_await.Count = 0", 5000
        Case 5
            TB_Eq "mode stop: the playing sound's events posted once", TB_Seen("tb_snd_a_stopped"), 1
            TB_Eq "mode stop: a sound that never played posts nothing", TB_Seen("tb_snd_b_stopped"), 0
            TB_Eq "mode stop: stop items post nothing for a sound not playing", TB_Seen("tb_snd_stop_b_done"), 0
            TB_Eq "mode stop: the earlier stop was not repeated", TB_Seen("tb_snd_stop_a_done"), 1
            Scenario_sound_player_stopped = 300
        Case Else
            Scenario_sound_player_stopped = TB_DONE
    End Select
End Function
