'*******************************************
'  Configuration for optional GLF features
'*******************************************
' Each block configures one feature that not every GLF build has. A block that
' fails (the build has no such setting) is skipped, and scenarios for it fail at
' TB_Require instead of stopping the whole run.

Dim tb_features : Set tb_features = CreateObject("Scripting.Dictionary")   'feature name -> True

Sub TB_ConfigureFeatures()
    TB_Feature "logic_blocks", "TB_ConfigLogicBlocks"
    TB_Feature "bonus", "TB_ConfigBonus"
    TB_Feature "game_players", "TB_ConfigGamePlayers"
    TB_Feature "credits", "TB_ConfigCredits"
    TB_Feature "kickbacks", "TB_ConfigKickbacks"
    TB_Feature "carousel", "TB_ConfigCarousel"
    TB_Feature "attract", "TB_ConfigAttract"
    TB_Feature "match", "TB_ConfigMatch"
    TB_Feature "sounds", "TB_ConfigSounds"
    TB_Feature "early_ball_save", "TB_ConfigBallSaves"
End Sub

Sub TB_Feature(feature, config_sub)
    Dim failed
    On Error Resume Next
    Err.Clear
    Dim handler : Set handler = GetRef(config_sub)
    handler
    failed = (Err.Number <> 0)
    Err.Clear
    On Error Goto 0
    If Not failed Then
        tb_features.Add feature, True
    End If
End Sub

'Accruals and sequences
Sub TB_ConfigLogicBlocks()
    With CreateGlfMode("tb_logic", 600)
        .StartEvents = Array("tb_start_logic")
        .StopEvents = Array("tb_stop_logic")
        With .Accruals("acc")
            .Events = Array("tb_acc_a", "tb_acc_b, tb_acc_b2", "tb_acc_c")
        End With
        With .Sequences("seq")
            .Events = Array("tb_seq_1", "tb_seq_2", "tb_seq_3")
        End With
        'Keeps its progress per player and stays usable after it completes
        With .Accruals("acc_keep")
            .Events = Array("tb_keep_a", "tb_keep_b")
            .PersistState = True
            .ResetOnComplete = False
            .DisableOnComplete = False
            .ResetEvents = Array("tb_keep_reset")
        End With
        'Only counts once it is enabled
        With .Sequences("seq_gated")
            .Events = Array("tb_gated_1", "tb_gated_2")
            .EnableEvents = Array("tb_gated_enable")
            .EventsWhenComplete = Array("tb_gated_done")
        End With
    End With
End Sub

'End-of-ball bonus. It runs at the end of every ball in every scenario, so the delays are short.
'With no hits to count it only posts the total.
Sub TB_ConfigBonus()
    With EnableGlfBonus()
        .DisplayDelayMs = 400
        .HurryUpDelayMs = 20
        .HurryUpEvent = "tb_bonus_hurry"
        With .Entries("ramps")
            .Score = 1000
            .PlayerScoreEntry = "tb_ramps"
            .ResetPlayerScoreEntry = True
        End With
        With .Entries("loops")
            .Score = 250
            .PlayerScoreEntry = "tb_loops"
        End With
        With .Entries("never")
            .Score = 100
            .PlayerScoreEntry = "tb_never_set"
        End With
    End With
End Sub

'Up to three players, so a fourth is refused
Sub TB_ConfigGamePlayers()
    GlfGameSettings().MaxPlayers = 3
    'Holds the start of a ball, for a player who has tb_intro set
    With CreateGlfMode("tb_ball_intro", 700)
        .StartEvents = Array("ball_starting{current_player.tb_intro==1}")
        .StopEvents = Array("tb_intro_done")
        .UseWaitQueue = True
    End With
End Sub

'A relay listener that refuses whatever is asked. Scenarios add and remove it.
Function TB_Refuse(args)
    TB_Refuse = False
End Function

'Coin play. Starts on free play so other scenarios can start games; the credits
'scenario switches to credit play, and the runner switches back after every scenario.
'A game costs 0.50 and 2.00 buys five, so a credit is two units of 0.25.
Sub TB_ConfigCredits()
    With EnableGlfCredits()
        .MaxCredits = 4
        .PersistCredits = False
        .ServiceCreditsSwitch = "s_tb_service"
        With .Switches("s_tb_coin_quarter")
            .Value = 0.25
        End With
        With .Switches("s_tb_coin_dollar")
            .Value = 1
        End With
        .AddPricingTier 0.5, 1
        .AddPricingTier 2, 5
        With .Events("tb_award_credit")
            .Credits = 1
        End With
    End With
End Sub

'A kickback that goes out once it has fired
Dim tb_kick_actions : tb_kick_actions = 0

Sub TB_ConfigKickbacks()
    With CreateGlfKickback("tb_kick")
        .Switch = "s_tb_kick"
        .ActionCallback = "TB_KickAction"
        .EnableEvents = Array("tb_kick_on")
        .DisableEvents = Array("kickback_tb_kick_fired", "ball_will_end")
    End With
End Sub

Sub TB_KickAction(args)
    If args(0) = 1 Then
        tb_kick_actions = tb_kick_actions + 1
    End If
End Sub

'A carousel of three items plus one whose condition is never true, and a carousel with nothing to offer
Sub TB_ConfigCarousel()
    With CreateGlfMode("tb_carousel", 650)
        .StartEvents = Array("tb_start_carousel")
        .StopEvents = Array("tb_stop_carousel")
        With .Carousel()
            .SelectableItems = Array("one", "two", "never{game.balls_in_play==99}", "three")
            .NextItemEvents = Array("tb_car_next")
            .PreviousItemEvents = Array("tb_car_prev")
            .SelectItemEvents = Array("tb_car_select")
            .BlockEvents = Array("tb_car_block")
            .ReleaseEvents = Array("tb_car_release")
        End With
    End With
    With CreateGlfMode("tb_carousel_empty", 651)
        .StartEvents = Array("tb_start_carousel_empty")
        .StopEvents = Array("tb_stop_carousel_empty")
        With .Carousel()
            .SelectableItems = Array("never{game.balls_in_play==99}")
        End With
    End With
End Sub

Sub TB_ConfigAttract()
    EnableGlfAttract()
End Sub

'End-of-game match with a short display time
Sub TB_ConfigMatch()
    With EnableGlfMatch()
        .MatchPercentage = 50
        .DisplayTimeMs = 300
    End With
End Sub

'Two long sounds on one bus, each with a play item and a stop item that post
'events when stopped. The sounds outlast any scenario, so they only stop when
'a scenario stops them.
Sub TB_ConfigSounds()
    CreateGlfSoundBus "tb"
    With CreateGlfSound("tb_snd_a")
        .File = "tb_snd_a"
        .Bus = "tb"
        .Duration = 600000
    End With
    With CreateGlfSound("tb_snd_b")
        .File = "tb_snd_b"
        .Bus = "tb"
        .Duration = 600000
    End With
    With CreateGlfMode("tb_sounds", 670)
        .StartEvents = Array("tb_start_sounds")
        .StopEvents = Array("tb_stop_sounds")
        With .SoundPlayer()
            With .EventName("tb_snd_play_a")
                .Key = "key_tb_play_a"
                .Sound = "tb_snd_a"
                .EventsWhenStopped = Array("tb_snd_a_stopped")
            End With
            With .EventName("tb_snd_play_b")
                .Key = "key_tb_play_b"
                .Sound = "tb_snd_b"
                .EventsWhenStopped = Array("tb_snd_b_stopped")
            End With
            With .EventName("tb_snd_stop_a")
                .Key = "key_tb_stop_a"
                .Sound = "tb_snd_a"
                .Action = "stop"
                .EventsWhenStopped = Array("tb_snd_stop_a_done")
            End With
            With .EventName("tb_snd_stop_b")
                .Key = "key_tb_stop_b"
                .Sound = "tb_snd_b"
                .Action = "stop"
                .EventsWhenStopped = Array("tb_snd_stop_b_done")
            End With
        End With
    End With
End Sub

'Ball saves, one mode each. Every save is enabled by its mode's start and launches the ball itself.
Sub TB_ConfigBallSaves()
    'One early save from an outlane switch. The first condition is never true.
    With CreateGlfMode("tb_bs_one", 680)
        .StartEvents = Array("tb_start_bs_one")
        .StopEvents = Array("tb_stop_bs_one")
        With .BallSaves("one")
            .AutoLaunch = True
            .EnableEvents = Array("mode_tb_bs_one_started", "tb_bs_one_enable")
            .EarlyBallSaveEvents = Array("s_tb_inlane_active{device.ball_saves.one.state == ""never""}", "s_tb_outlane_active{device.ball_saves.one.enabled == True}")
        End With
    End With
    'Saves without limit
    With CreateGlfMode("tb_bs_many", 681)
        .StartEvents = Array("tb_start_bs_many")
        .StopEvents = Array("tb_stop_bs_many")
        With .BallSaves("many")
            .AutoLaunch = True
            .BallsToSave = -1
            .EnableEvents = Array("mode_tb_bs_many_started")
            .EarlyBallSaveEvents = Array("s_tb_outlane_active")
        End With
    End With
    'Two saves
    With CreateGlfMode("tb_bs_two", 682)
        .StartEvents = Array("tb_start_bs_two")
        .StopEvents = Array("tb_stop_bs_two")
        With .BallSaves("two")
            .AutoLaunch = True
            .BallsToSave = 2
            .EnableEvents = Array("mode_tb_bs_two_started")
        End With
    End With
    'Only the last ball
    With CreateGlfMode("tb_bs_last", 683)
        .StartEvents = Array("tb_start_bs_last")
        .StopEvents = Array("tb_stop_bs_last")
        With .BallSaves("last")
            .AutoLaunch = True
            .OnlyLastBall = True
            .EnableEvents = Array("mode_tb_bs_last_started")
        End With
    End With
    'Holds a saved ball back until an event
    With CreateGlfMode("tb_bs_wait", 684)
        .StartEvents = Array("tb_start_bs_wait")
        .StopEvents = Array("tb_stop_bs_wait")
        With .BallSaves("wait")
            .AutoLaunch = True
            .BallsToSave = -1
            .EnableEvents = Array("mode_tb_bs_wait_started")
            .DelayedEjectEvents = Array("tb_bs_wait_eject")
        End With
    End With
    'Holds a saved ball back for four seconds
    With CreateGlfMode("tb_bs_delay", 685)
        .StartEvents = Array("tb_start_bs_delay")
        .StopEvents = Array("tb_stop_bs_delay")
        With .BallSaves("delay")
            .AutoLaunch = True
            .EjectDelay = 4000
            .EnableEvents = Array("mode_tb_bs_delay_started")
        End With
    End With
    'Timer states. The timer start event has a condition.
    With CreateGlfMode("tb_bs_timed", 686)
        .StartEvents = Array("tb_start_bs_timed")
        .StopEvents = Array("tb_stop_bs_timed")
        With .BallSaves("timed")
            .ActiveTime = 2000
            .HurryUpTime = 1000
            .GracePeriod = 1000
            .EnableEvents = Array("mode_tb_bs_timed_started")
            .TimerStartEvents = Array("tb_bs_timer{current_player.tb_bs_go == 1}")
        End With
    End With
End Sub

'A ball in play rolls over the outlane switch. Like a real switch, the event carries the ball.
Sub TB_Outlane()
    TB_SwitchActive "s_tb_outlane", TB_PenTake()
End Sub
