'A widget gets its action and the values of the event that shows it.
'Covers feat/widget-action-and-kwargs.
Dim tb_media : Set tb_media = Nothing

TB_Scenario "widget_player"

Function Scenario_widget_player(stage)
    Scenario_widget_player = 0
    If stage = 0 Then
        If Not TB_Require("widgets") Then
            Scenario_widget_player = TB_DONE
            Exit Function
        End If
    End If
    Select Case stage
        Case 0
            Set tb_media = New TbMedia
            Set bcpController = tb_media
            useBcp = True
            TB_Post "tb_start_widgets"
            Scenario_widget_player = 300
        Case 1
            Dim values : Set values = GlfKwargs()
            values.Add "value", 7
            DispatchPinEvent "tb_widget_show", values
            Scenario_widget_player = 200
        Case 2
            TB_Eq "one call", tb_media.Calls, 1
            TB_Eq "action", tb_media.Action, "play"
            TB_Eq "value of the event", tb_media.Value, 7
            TB_Post "tb_widget_hide"
            Scenario_widget_player = 200
        Case 3
            TB_Eq "remove is passed on", tb_media.Action, "remove"
            TB_Eq "no values", tb_media.HasValues, False
            'A switch event carries the ball
            DispatchPinEvent "tb_widget_show", New TbLamp
            Scenario_widget_player = 200
        Case 4
            TB_Eq "shown on a switch event", tb_media.Calls, 3
            TB_Eq "a ball is not passed on as values", tb_media.HasValues, False
            TB_Post "tb_stop_widgets"
            Scenario_widget_player = 300
        Case 5
            useBcp = False
            bcpController = Null
        Case Else
            Scenario_widget_player = TB_DONE
    End Select
End Function
