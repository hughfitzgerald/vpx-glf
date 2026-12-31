Class BallSave

    Private m_name
    Private m_mode
    Private m_priority
    Private m_active_time
    Private m_grace_period
    Private m_timer_start_events
    Private m_auto_launch
    Private m_balls_to_save
    Private m_saving_balls
    Private m_enabled
    Private m_timer_started
    Private m_hurry_up_time
    Private m_early_ball_save_events
    Private m_delayed_eject_events
    Private m_eject_delay
    Private m_only_last_ball
    Private m_state
    Private m_early_saved       'balls already replaced by an early save that have not drained yet
    Private m_scheduled_balls   'saved balls waiting for a delayed eject event
    Private m_release_queue     'saved balls waiting to leave the trough: id -> earliest release time
    Private m_release_id
    Private m_next_release_time
    private m_base_device
    Private m_debug

    Public Property Get Name(): Name = m_name: End Property
    Public Property Get AutoLaunch(): AutoLaunch = m_auto_launch: End Property
    Public Property Let ActiveTime(value) : m_active_time = Glf_ParseInput(value) : End Property
    Public Property Let GracePeriod(value) : m_grace_period = Glf_ParseInput(value) : End Property
    Public Property Let HurryUpTime(value) : m_hurry_up_time = Glf_ParseInput(value) : End Property
    Public Property Let EnableEvents(value) : m_base_device.EnableEvents = value : End Property
    Public Property Let DisableEvents(value) : m_base_device.DisableEvents = value : End Property

    Public Property Let TimerStartEvents(value)
        Dim x
        For x=0 to UBound(value)
            Dim newEvent : Set newEvent = (new GlfEvent)(value(x))
            m_timer_start_events.Add newEvent.Raw, newEvent
        Next
    End Property
    Public Property Let EarlyBallSaveEvents(value)
        Dim x
        For x=0 to UBound(value)
            Dim newEvent : Set newEvent = (new GlfEvent)(value(x))
            m_early_ball_save_events.Add newEvent.Raw, newEvent
        Next
    End Property
    Public Property Let DelayedEjectEvents(value)
        If UBound(value) > -1 And Not IsNull(m_eject_delay) Then
            Err.Raise 5, m_name, "Cannot use DelayedEjectEvents and EjectDelay at the same time."
        End If
        Dim x
        For x=0 to UBound(value)
            Dim newEvent : Set newEvent = (new GlfEvent)(value(x))
            m_delayed_eject_events.Add newEvent.Raw, newEvent
        Next
    End Property
    Public Property Let EjectDelay(value)
        If m_delayed_eject_events.Count > 0 Then
            Err.Raise 5, m_name, "Cannot use DelayedEjectEvents and EjectDelay at the same time."
        End If
        m_eject_delay = Glf_ParseInput(value)
    End Property
    Public Property Let OnlyLastBall(value) : m_only_last_ball = value : End Property
    Public Property Let AutoLaunch(value) : m_auto_launch = value : End Property
    Public Property Let BallsToSave(value) : m_balls_to_save = value : End Property
    Public Property Get GetValue(value)
        Select Case LCase(value)
            Case "enabled":
                GetValue = m_enabled
            Case "timer_started":
                GetValue = m_timer_started
            Case "state":
                GetValue = m_state
            Case "saves_remaining":
                If m_enabled Then
                    GetValue = m_saving_balls
                Else
                    GetValue = 0
                End If
        End Select
    End Property
    'How many more balls are out on the table than glf_BIP says because of this ball save.
    'Positive while an early saved ball has yet to drain, negative while a saved ball has
    'yet to leave the trough.
    Public Property Get ExtraBalls() : ExtraBalls = m_early_saved - m_scheduled_balls - m_release_queue.Count : End Property
    Public Property Get IsDebug()
        If m_debug Then : IsDebug = 1 : Else : IsDebug = 0 : End If
    End Property
    Public Property Let Debug(value)
        m_debug = value
        m_base_device.Debug = value
    End Property

	Public default Function init(name, mode)
        m_name = "ball_save_" & name
        m_mode = mode.Name
        m_priority = mode.Priority
        m_active_time = Null
	    m_grace_period = Null
        m_hurry_up_time = Null
        Set m_timer_start_events = CreateObject("Scripting.Dictionary")
	    m_auto_launch = False
	    m_balls_to_save = 1
        m_enabled = False
        m_timer_started = False
        Set m_early_ball_save_events = CreateObject("Scripting.Dictionary")
        Set m_delayed_eject_events = CreateObject("Scripting.Dictionary")
        m_eject_delay = Null
        m_only_last_ball = False
        m_saving_balls = 0
        m_state = "disabled"
        m_early_saved = 0
        m_scheduled_balls = 0
        Set m_release_queue = CreateObject("Scripting.Dictionary")
        m_release_id = 0
        m_next_release_time = 0
        m_debug = False
        Set m_base_device = (new GlfBaseModeDevice)(mode, "ball_save", Me)
        'Ball saves in different modes may share a name; device.ball_saves reads the first
        If glf_ball_saves.Exists(name) Then
            glf_ball_saves.Add mode.Name & "." & name, Me
        Else
            glf_ball_saves.Add name, Me
        End If
	    Set Init = Me
	End Function

    Public Sub Activate()
        Dim evt
        For Each evt in m_timer_start_events.Keys
            AddPinEventListener m_timer_start_events(evt).EventName, m_name & "_timer_start", "BallSaveEventHandler", m_priority+m_timer_start_events(evt).Priority, Array("timer_start", Me, m_timer_start_events(evt))
        Next
        For Each evt in m_early_ball_save_events.Keys
            AddPinEventListener m_early_ball_save_events(evt).EventName, m_name & "_" & evt & "_early_ball_save", "BallSaveEventHandler", m_priority+m_early_ball_save_events(evt).Priority, Array("early_ball_save", Me, m_early_ball_save_events(evt))
        Next
        For Each evt in m_delayed_eject_events.Keys
            AddPinEventListener m_delayed_eject_events(evt).EventName, m_name & "_" & evt & "_delayed_eject", "BallSaveEventHandler", m_priority+m_delayed_eject_events(evt).Priority, Array("delayed_eject", Me, m_delayed_eject_events(evt))
        Next
    End Sub

    Public Sub Deactivate()
        Disable()
        Dim evt
        For Each evt in m_timer_start_events.Keys
            RemovePinEventListener m_timer_start_events(evt).EventName, m_name & "_timer_start"
        Next
        For Each evt in m_early_ball_save_events.Keys
            RemovePinEventListener m_early_ball_save_events(evt).EventName, m_name & "_" & evt & "_early_ball_save"
        Next
        For Each evt in m_delayed_eject_events.Keys
            RemovePinEventListener m_delayed_eject_events(evt).EventName, m_name & "_" & evt & "_delayed_eject"
        Next
        'Nothing is left to post the event, so give back any ball still waiting for it
        DelayedEject()
    End Sub

    Public Sub Enable()
        If m_enabled = True Then
            Exit Sub
        End If
        m_enabled = True
        m_state = "enabled"
        m_saving_balls = m_balls_to_save
        Log "Enabling. Auto launch: "&m_auto_launch&", Balls to save: "&m_balls_to_save
        AddPinEventListener GLF_BALL_DRAIN, m_name & "_ball_drain", "BallSaveEventHandler", 1000, Array("drain", Me)
        DispatchPinEvent m_name&"_enabled", Null
        If UBound(m_timer_start_events.Keys) = -1 Then
            Log "Timer Starting as no timer start events are set"
            TimerStart()
        End If
    End Sub

    Public Sub Disable
        'Disable ball save
        If m_enabled = False Then
            Exit Sub
        End If
        m_enabled = False
        m_state = "disabled"
        m_saving_balls = m_balls_to_save
        m_timer_started = False
        Log "Disabling..."
        RemovePinEventListener GLF_BALL_DRAIN, m_name & "_ball_drain"
        RemoveDelay m_name&"_disable"
        RemoveDelay m_name&"_grace_period"
        RemoveDelay m_name&"_hurry_up_time"
        DispatchPinEvent m_name&"_disabled", Null
    End Sub

    'The ball is over, or the game was cancelled. No ball is owed to the player any more, and
    'a ball that was saved early is no longer expected at the drain.
    Public Sub BallEnded()
        'As in MPF, a save with no DisableEvents of its own ends with the ball
        If m_base_device.DisableEvents.Count = 0 Then
            Disable()
        End If
        If m_early_saved > 0 Then
            m_early_saved = 0
            RemovePinEventListener GLF_BALL_DRAIN, m_name & "_early_ball_drain"
        End If
        ForgetQueuedBalls()
    End Sub

    Private Sub ForgetQueuedBalls()
        m_scheduled_balls = 0
        m_release_queue.RemoveAll
        RemoveDelay m_name&"_queued_release"
    End Sub

    Private Function NumberOfBallsToSave(balls)
        NumberOfBallsToSave = 0
        If glf_gameStarted = False Or glf_BIP <= 0 Then
            Log "Received request to save ball, but no balls are in play. Discarding request."
            Exit Function
        End If
        If m_only_last_ball = True And glf_BIP > 1 Then
            Log "Will only save last ball but " & glf_BIP & " are in play."
            Exit Function
        End If
        Dim balls_to_save : balls_to_save = balls
        If balls_to_save > glf_BIP Then
            balls_to_save = glf_BIP
        End If
        If m_balls_to_save >= 0 And balls_to_save > m_saving_balls Then
            balls_to_save = m_saving_balls
        End If
        NumberOfBallsToSave = balls_to_save
    End Function

    Private Sub SaveBalls(balls, is_early)
        Dim kwargs : Set kwargs = GlfKwargs()
        kwargs.Add "balls", balls
        kwargs.Add "early_save", is_early
        DispatchPinEvent m_name&"_saving_ball", kwargs

        If m_delayed_eject_events.Count > 0 Then
            m_scheduled_balls = m_scheduled_balls + balls
        ElseIf Not IsNull(m_eject_delay) Then
            QueueBalls balls, GetRef(m_eject_delay(0))(Null)
        ElseIf is_early Then
            QueueBalls balls, 0
        Else
            'Give the drained ball time to settle in the trough
            QueueBalls balls, 1000
        End If

        If m_balls_to_save >= 0 Then
            m_saving_balls = m_saving_balls - balls
            If m_saving_balls <= 0 Then
                Disable()
            End If
        End If
    End Sub

    'Returns how many of the drained balls are not saved.
    Public Function Drain(balls)
        Drain = balls
        If m_enabled = False Or balls <= 0 Then
            Exit Function
        End If
        Dim balls_to_save : balls_to_save = NumberOfBallsToSave(balls)
        If balls_to_save <= 0 Then
            Exit Function
        End If
        Log "Ball(s) drained while active. Requesting new one(s). Auto launch: "& m_auto_launch
        SaveBalls balls_to_save, False
        Drain = balls - balls_to_save
    End Function

    'Replace a ball that is about to drain, without waiting for it. When it does drain,
    'EarlyBallDrain takes it out of the count.
    Public Sub EarlyBallSave()
        If m_enabled = False Then
            Exit Sub
        End If
        If NumberOfBallsToSave(1) <= 0 Then
            Exit Sub
        End If
        If m_early_saved > 0 Then
            Log "Already performed an early ball save. Ball needs to drain first."
            Exit Sub
        End If
        Log "Performing early ball save."
        m_early_saved = m_early_saved + 1
        'Above every ball save's own drain listener, so the ball is not saved twice
        AddPinEventListener GLF_BALL_DRAIN, m_name & "_early_ball_drain", "BallSaveEventHandler", 1001, Array("early_drain", Me)
        SaveBalls 1, True
    End Sub

    Public Function EarlyBallDrain(balls)
        EarlyBallDrain = balls
        If m_early_saved > 0 And balls > 0 Then
            Log "Early saved ball drained."
            m_early_saved = m_early_saved - 1
            RemovePinEventListener GLF_BALL_DRAIN, m_name & "_early_ball_drain"
            EarlyBallDrain = balls - 1
        End If
    End Function

    Public Sub DelayedEject()
        If m_scheduled_balls > 0 Then
            Dim balls : balls = m_scheduled_balls
            m_scheduled_balls = 0
            QueueBalls balls, 0
        End If
    End Sub

    Private Sub QueueBalls(balls, delay_ms)
        Dim i
        For i = 1 To balls
            m_release_id = m_release_id + 1
            m_release_queue.Add m_release_id, gametime + delay_ms
        Next
        ScheduleRelease()
    End Sub

    'Wait for the first ball due, but at least until the last release is out of the way
    Private Sub ScheduleRelease()
        If m_release_queue.Count = 0 Then
            Exit Sub
        End If
        Dim id, due : due = Null
        For Each id in m_release_queue.Keys
            If IsNull(due) Then
                due = m_release_queue(id)
            ElseIf m_release_queue(id) < due Then
                due = m_release_queue(id)
            End If
        Next
        If due < m_next_release_time Then
            due = m_next_release_time
        End If
        If due < gametime Then
            due = gametime
        End If
        SetDelay m_name&"_queued_release", "BallSaveEventHandler" , Array(Array("queue_release", Me),Null), due - gametime
    End Sub

    'Release one saved ball if the trough and the plunger are ready for it, then line up the next
    Public Sub ReleaseQueuedBall()
        If glf_BIP <= 0 Then
            'The ball or the game ended while the saved ball was waiting
            ForgetQueuedBalls()
            Exit Sub
        End If
        If glf_plunger.IsReadyToReceive = True And ballInReleasePostion = True Then
            Dim id, first_id : first_id = Null
            For Each id in m_release_queue.Keys
                If IsNull(first_id) Then
                    first_id = id
                ElseIf m_release_queue(id) < m_release_queue(first_id) Then
                    first_id = id
                End If
            Next
            If IsNull(first_id) Then
                Exit Sub
            End If
            m_release_queue.Remove first_id
            Glf_ReleaseBall(Null)
            If m_auto_launch = True Then
                SetDelay m_name&"_auto_launch", "BallSaveEventHandler" , Array(Array("auto_launch", Me),Null), 500
            End If
        End If
        m_next_release_time = gametime + 1000
        ScheduleRelease()
    End Sub

    Public Sub TimerStart
        'Start the timer.
        'This is usually called after the ball was ejected while the ball save may have been enabled earlier.
        If m_timer_started=True Or m_enabled=False Then
            Exit Sub
        End If
        m_timer_started=True
        DispatchPinEvent m_name&"_timer_start", Null
        If Not IsNull(m_active_time) Then
            Dim active_time : active_time = GetRef(m_active_time(0))(Null)
            Dim grace_period, hurry_up_time
            If Not IsNull(m_grace_period) Then
                grace_period = GetRef(m_grace_period(0))(Null)
            Else
                grace_period = 0
            End If
            If Not IsNull(m_hurry_up_time) Then
                hurry_up_time = GetRef(m_hurry_up_time(0))(Null)
            Else
                hurry_up_time = 0
            End If
            Log "Starting ball save timer: " & active_time
            Log "gametime: "& gametime & ". disabled at: " & gametime+active_time+grace_period
            SetDelay m_name&"_disable", "BallSaveEventHandler" , Array(Array("disable", Me),Null), active_time+grace_period
            SetDelay m_name&"_grace_period", "BallSaveEventHandler", Array(Array("grace_period", Me),Null), active_time
            SetDelay m_name&"_hurry_up_time", "BallSaveEventHandler", Array(Array("hurry_up_time", Me), Null), active_time-hurry_up_time
        End If
    End Sub

    Public Sub EnterGracePeriod
        m_state = "grace_period"
        DispatchPinEvent m_name & "_grace_period", Null
    End Sub

    Public Sub EnterHurryUpTime
        m_state = "hurry_up"
        DispatchPinEvent m_name & "_hurry_up", Null
    End Sub

    Private Sub Log(message)
        If m_debug = True Then
            glf_debugLog.WriteToLog m_name, message
        End If
    End Sub

    Public Function ToYaml
        Dim yaml
        yaml = "  " & Replace(m_name, "ball_save_", "") & ":" & vbCrLf
        If Not IsNull(m_active_time) Then
            yaml = yaml & "    active_time: " & m_active_time(1) & "ms" & vbCrLf
        End If
        If Not IsNull(m_grace_period) Then
            yaml = yaml & "    grace_period: " & m_grace_period(1) & "ms" & vbCrLf        
        End If
        If Not IsNull(m_hurry_up_time) Then
            yaml = yaml & "    hurry_up_time: " & m_hurry_up_time(1) & "ms" & vbCrLf
        End If
        yaml = yaml & "    enable_events: "
        Dim evt,x : x = 0
        For Each evt in m_base_device.EnableEvents.Keys
            yaml = yaml & m_base_device.EnableEvents()(evt).Raw
            If x <> UBound(m_base_device.EnableEvents.Keys) Then
                yaml = yaml & ", "
            End If
            x = x +1
        Next
        yaml = yaml & vbCrLf
        If UBound(m_timer_start_events.Keys) > -1 Then
            yaml = yaml & "    timer_start_events: "
            x=0
            For Each evt in m_timer_start_events.Keys
                yaml = yaml & m_timer_start_events(evt).Raw
                If x <> UBound(m_timer_start_events.Keys) Then
                    yaml = yaml & ", "
                End If
                x = x +1
            Next
            yaml = yaml & vbCrLf
        End If
        yaml = yaml & "    auto_launch: " & LCase(m_auto_launch) & vbCrLf
        yaml = yaml & "    balls_to_save: " & m_balls_to_save & vbCrLf
        If m_only_last_ball = True Then
            yaml = yaml & "    only_last_ball: true" & vbCrLf
        End If
        If Not IsNull(m_eject_delay) Then
            yaml = yaml & "    eject_delay: " & m_eject_delay(1) & "ms" & vbCrLf
        End If
        yaml = yaml & EventsToYaml("early_ball_save_events", m_early_ball_save_events)
        yaml = yaml & EventsToYaml("delayed_eject_events", m_delayed_eject_events)

        ' Add disable_events if any exist
        If m_base_device.DisableEvents.Count > 0 Then
            yaml = yaml & "    disable_events: "
            x = 0
            For Each evt in m_base_device.DisableEvents.Keys
                yaml = yaml & m_base_device.DisableEvents()(evt).Raw
                If x <> UBound(m_base_device.DisableEvents.Keys) Then
                    yaml = yaml & ", "
                End If
                x = x + 1
            Next
            yaml = yaml & vbCrLf
        End If
        
        ' Add debug setting if enabled
        If m_debug Then
            yaml = yaml & "    debug: true" & vbCrLf
        End If
        
        ToYaml = yaml
    End Function

    Private Function EventsToYaml(setting, events)
        EventsToYaml = ""
        If events.Count > 0 Then
            EventsToYaml = "    " & setting & ": " & Join(events.Keys, ", ") & vbCrLf
        End If
    End Function
End Class

Function BallSaveEventHandler(args)
    Dim ownProps, kwargs : ownProps = args(0)
    If IsObject(args(1)) Then
        Set kwargs = args(1)
    Else
        kwargs = args(1)
    End If
    Dim evt : evt = ownProps(0)
    Dim ballSave : Set ballSave = ownProps(1)
    'Check if the evt has a condition to evaluate
    Dim run_event : run_event = True
    If UBound(ownProps) = 2 Then
        run_event = ownProps(2).Evaluate()
    End If
    If run_event Then
        Select Case evt
            Case "disable"
                ballSave.Disable
            Case "grace_period"
                ballSave.EnterGracePeriod
            Case "hurry_up_time"
                ballSave.EnterHurryUpTime
            Case "drain"
                kwargs = ballSave.Drain(kwargs)
            Case "early_drain"
                kwargs = ballSave.EarlyBallDrain(kwargs)
            Case "early_ball_save"
                ballSave.EarlyBallSave
            Case "delayed_eject"
                ballSave.DelayedEject
            Case "timer_start"
                ballSave.TimerStart
            Case "queue_release"
                ballSave.ReleaseQueuedBall
            Case "auto_launch"
                If glf_plunger.HasBall = True Then
                    glf_plunger.Eject
                Else
                    SetDelay ballSave.Name&"_auto_launch", "BallSaveEventHandler" , Array(Array("auto_launch", ballSave), Null), 500
                End If
        End Select
    End If
    If IsObject(args(1)) Then
        Set BallSaveEventHandler = kwargs
    Else
        BallSaveEventHandler = kwargs
    End If
End Function

'****************************
' Ball saves at the end of a ball
' Event Listeners:
AddPinEventListener GLF_BALL_WILL_END, "ball_saves_ball_ended", "Glf_BallSavesBallEnded", 10, Null
AddPinEventListener "game_ended", "ball_saves_ball_ended", "Glf_BallSavesBallEnded", 10, Null
'
'*****************************
Function Glf_BallSavesBallEnded(args)
    Dim ball_save
    For Each ball_save in glf_ball_saves.Items()
        ball_save.BallEnded
    Next
    If IsObject(args(1)) Then
        Set Glf_BallSavesBallEnded = args(1)
    Else
        Glf_BallSavesBallEnded = args(1)
    End If
End Function

'How many more balls are out on the table than glf_BIP says. Not zero only while an early
'saved ball has yet to drain, or a saved ball has yet to leave the trough.
Function Glf_BallSaveExtraBalls()
    Dim ball_save, total
    total = 0
    For Each ball_save in glf_ball_saves.Items()
        total = total + ball_save.ExtraBalls
    Next
    Glf_BallSaveExtraBalls = total
End Function
