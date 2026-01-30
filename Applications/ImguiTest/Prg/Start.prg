// ImguiTest - Start.prg
// Main entry point with logging

USING System
USING System.IO
USING System.Numerics
USING System.Collections.Generic
USING ImGuiNET
USING Silk.NET.Input
USING Silk.NET.OpenGL
USING Silk.NET.Windowing
USING Silk.NET.OpenGL.Extensions.ImGui

//=============================================================================
// LOGGER - Simple file logger for debugging
//=============================================================================
STATIC CLASS Logger
    PRIVATE STATIC m_cLogPath AS STRING
    PRIVATE STATIC m_oLock AS OBJECT

    STATIC CONSTRUCTOR()
        m_oLock := OBJECT{}
        LOCAL lcExePath := System.Reflection.Assembly.GetExecutingAssembly():Location AS STRING
        LOCAL lcExeDir := Path.GetDirectoryName(lcExePath) AS STRING
        m_cLogPath := Path.Combine(lcExeDir, "ImguiTest.log")

        // Clear old log on startup
        TRY
            IF File.Exists(m_cLogPath)
                File.Delete(m_cLogPath)
            ENDIF
        CATCH
            // Ignore
        END TRY
    END CONSTRUCTOR

    PUBLIC STATIC METHOD Write(tcMessage AS STRING) AS VOID
        TRY
            BEGIN LOCK m_oLock
                LOCAL lcTimestamp := DateTime.Now:ToString("yyyy-MM-dd HH:mm:ss.fff") AS STRING
                LOCAL lcLine := String.Format("[{0}] {1}", lcTimestamp, tcMessage) AS STRING
                File.AppendAllText(m_cLogPath, lcLine + Environment.NewLine)
            END LOCK
        CATCH
            // Silently ignore logging errors
        END TRY
    END METHOD

    PUBLIC STATIC METHOD LogException(tcContext AS STRING, toEx AS Exception) AS VOID
        Write(String.Format("EXCEPTION in {0}:", tcContext))
        Write(String.Format("  Type: {0}", toEx:GetType():FullName))
        Write(String.Format("  Message: {0}", toEx:Message))
        IF toEx:StackTrace != NULL
            Write(String.Format("  StackTrace: {0}", toEx:StackTrace))
        ENDIF
        IF toEx:InnerException != NULL
            Write(String.Format("  InnerException: {0} - {1}", toEx:InnerException:GetType():FullName, toEx:InnerException:Message))
        ENDIF
    END METHOD
END CLASS

//=============================================================================
// MAIN ENTRY POINT
//=============================================================================
FUNCTION Start() AS VOID
    // Set up global exception handlers FIRST
    AppDomain.CurrentDomain:UnhandledException += UnhandledExceptionEventHandler{ { s, e => OnUnhandledException(s, e) } }

    Logger.Write("========================================")
    Logger.Write("ImguiTest Application Starting")
    Logger.Write("========================================")
    Logger.Write(String.Format("CLR Version: {0}", Environment.Version:ToString()))
    Logger.Write(String.Format("OS: {0}", Environment.OSVersion:ToString()))
    Logger.Write(String.Format("64-bit Process: {0}", Environment.Is64BitProcess))
    Logger.Write(String.Format("Current Directory: {0}", Environment.CurrentDirectory))
    Logger.Write(String.Format("EXE Location: {0}", System.Reflection.Assembly.GetExecutingAssembly():Location))

    TRY
        Logger.Write("Checking required assemblies...")

        // Check if Silk.NET assemblies are loadable
        TRY
            Logger.Write("  Loading Silk.NET.Windowing.Common...")
            LOCAL loWindowingAsm := System.Reflection.Assembly.Load("Silk.NET.Windowing.Common") AS System.Reflection.Assembly
            Logger.Write(String.Format("  Loaded: {0}", loWindowingAsm:FullName))
        CATCH ex AS Exception
            Logger.LogException("Failed to load Silk.NET.Windowing.Common", ex)
        END TRY

        TRY
            Logger.Write("  Loading Silk.NET.OpenGL...")
            LOCAL loOpenGLAsm := System.Reflection.Assembly.Load("Silk.NET.OpenGL") AS System.Reflection.Assembly
            Logger.Write(String.Format("  Loaded: {0}", loOpenGLAsm:FullName))
        CATCH ex AS Exception
            Logger.LogException("Failed to load Silk.NET.OpenGL", ex)
        END TRY

        TRY
            Logger.Write("  Loading Silk.NET.OpenGL.Extensions.ImGui...")
            LOCAL loImGuiAsm := System.Reflection.Assembly.Load("Silk.NET.OpenGL.Extensions.ImGui") AS System.Reflection.Assembly
            Logger.Write(String.Format("  Loaded: {0}", loImGuiAsm:FullName))
        CATCH ex AS Exception
            Logger.LogException("Failed to load Silk.NET.OpenGL.Extensions.ImGui", ex)
        END TRY

        TRY
            Logger.Write("  Loading ImGui.NET...")
            LOCAL loImGuiNetAsm := System.Reflection.Assembly.Load("ImGui.NET") AS System.Reflection.Assembly
            Logger.Write(String.Format("  Loaded: {0}", loImGuiNetAsm:FullName))
        CATCH ex AS Exception
            Logger.LogException("Failed to load ImGui.NET", ex)
        END TRY

        Logger.Write("Creating ImGuiApplication...")
        VAR loApp := ImGuiApplication{}
        Logger.Write("ImGuiApplication created successfully")

        Logger.Write("Calling Run()...")
        loApp:Run()
        Logger.Write("Run() completed normally")
    CATCH ex AS Exception
        Logger.LogException("Start()", ex)
    END TRY

    Logger.Write("Application exiting")
    RETURN

FUNCTION OnUnhandledException(toSender AS OBJECT, toArgs AS UnhandledExceptionEventArgs) AS VOID
    Logger.Write("*** UNHANDLED EXCEPTION ***")
    IF toArgs:ExceptionObject IS Exception
        LOCAL ex := (Exception)toArgs:ExceptionObject AS Exception
        Logger.LogException("UnhandledException", ex)
    ELSE
        Logger.Write(String.Format("Exception object: {0}", toArgs:ExceptionObject:ToString()))
    ENDIF
    Logger.Write(String.Format("IsTerminating: {0}", toArgs:IsTerminating))
    RETURN

//=============================================================================
// MODEL - Data representation
//=============================================================================
CLASS PersonModel
    PRIVATE m_cFirstName AS STRING
    PRIVATE m_cLastName AS STRING
    PRIVATE m_cEmail AS STRING
    PRIVATE m_nAge AS INT
    PRIVATE m_lIsActive AS LOGIC
    PRIVATE m_nDepartmentIndex AS INT
    PRIVATE m_cNotes AS STRING
    
    PROPERTY cFirstName AS STRING
        GET
            RETURN m_cFirstName
        END GET
        SET
            IF m_cFirstName != value
                m_cFirstName := value
                OnPropertyChanged("cFirstName")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY cLastName AS STRING
        GET
            RETURN m_cLastName
        END GET
        SET
            IF m_cLastName != value
                m_cLastName := value
                OnPropertyChanged("cLastName")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY cEmail AS STRING
        GET
            RETURN m_cEmail
        END GET
        SET
            IF m_cEmail != value
                m_cEmail := value
                OnPropertyChanged("cEmail")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY nAge AS INT
        GET
            RETURN m_nAge
        END GET
        SET
            IF m_nAge != value
                m_nAge := value
                OnPropertyChanged("nAge")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY lIsActive AS LOGIC
        GET
            RETURN m_lIsActive
        END GET
        SET
            IF m_lIsActive != value
                m_lIsActive := value
                OnPropertyChanged("lIsActive")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY nDepartmentIndex AS INT
        GET
            RETURN m_nDepartmentIndex
        END GET
        SET
            IF m_nDepartmentIndex != value
                m_nDepartmentIndex := value
                OnPropertyChanged("nDepartmentIndex")
            ENDIF
        END SET
    END PROPERTY
    
    PROPERTY cNotes AS STRING
        GET
            RETURN m_cNotes
        END GET
        SET
            IF m_cNotes != value
                m_cNotes := value
                OnPropertyChanged("cNotes")
            ENDIF
        END SET
    END PROPERTY
    
    PUBLIC EVENT PropertyChanged AS EventHandler<PropertyChangedEventArgs>
    
    CONSTRUCTOR()
        m_cFirstName := ""
        m_cLastName := ""
        m_cEmail := ""
        m_nAge := 25
        m_lIsActive := TRUE
        m_nDepartmentIndex := 0
        m_cNotes := ""
    END CONSTRUCTOR
    
    PROTECTED METHOD OnPropertyChanged(tcPropertyName AS STRING) AS VOID
        IF PropertyChanged != NULL
            PropertyChanged:Invoke(SELF, PropertyChangedEventArgs{tcPropertyName})
        ENDIF
    END METHOD
END CLASS

CLASS PropertyChangedEventArgs INHERIT EventArgs
    PROPERTY cPropertyName AS STRING AUTO
    
    CONSTRUCTOR(tcPropertyName AS STRING)
        SELF:cPropertyName := tcPropertyName
    END CONSTRUCTOR
END CLASS

//=============================================================================
// VIEWMODEL / CONTROLLER - Business logic and binding
//=============================================================================
CLASS PersonViewModel
    PRIVATE m_oModel AS PersonModel
    PRIVATE m_oDepartments AS STRING[]
    PRIVATE m_oValidationErrors AS Dictionary<STRING, STRING>
    PRIVATE m_cStatusMessage AS STRING
    
    // Bound buffers for ImGui (ImGui requires mutable arrays)
    PUBLIC cFirstNameBuffer AS BYTE[]
    PUBLIC cLastNameBuffer AS BYTE[]
    PUBLIC cEmailBuffer AS BYTE[]
    PUBLIC nAgeValue AS INT
    PUBLIC lIsActiveValue AS LOGIC
    PUBLIC nDepartmentValue AS INT
    PUBLIC cNotesText AS STRING  // InputTextMultiline requires ref string
    
    PROPERTY oModel AS PersonModel GET m_oModel
    PROPERTY oDepartments AS STRING[] GET m_oDepartments
    PROPERTY cStatusMessage AS STRING GET m_cStatusMessage
    
    PROPERTY lHasErrors AS LOGIC
        GET
            RETURN m_oValidationErrors:Count > 0
        END GET
    END PROPERTY
    
    CONSTRUCTOR()
        m_oModel := PersonModel{}
        m_oDepartments := <STRING>{"Engineering", "Sales", "Marketing", "HR", "Finance"}
        m_oValidationErrors := Dictionary<STRING, STRING>{}
        m_cStatusMessage := ""
        
        // Initialize buffers
        cFirstNameBuffer := BYTE[]{128}
        cLastNameBuffer := BYTE[]{128}
        cEmailBuffer := BYTE[]{256}
        cNotesText := ""
        
        // Sync from model
        SyncFromModel()
        
        // Subscribe to model changes
        m_oModel:PropertyChanged += PropertyChangedEventHandler
    END CONSTRUCTOR
    
    PRIVATE METHOD PropertyChangedEventHandler(toSender AS OBJECT, toArgs AS PropertyChangedEventArgs) AS VOID
        m_cStatusMessage := String.Format("Property '{0}' changed", toArgs:cPropertyName)
    END METHOD
    
    PUBLIC METHOD SyncFromModel() AS VOID
        CopyStringToBuffer(m_oModel:cFirstName, cFirstNameBuffer)
        CopyStringToBuffer(m_oModel:cLastName, cLastNameBuffer)
        CopyStringToBuffer(m_oModel:cEmail, cEmailBuffer)
        cNotesText := m_oModel:cNotes ?? ""
        nAgeValue := m_oModel:nAge
        lIsActiveValue := m_oModel:lIsActive
        nDepartmentValue := m_oModel:nDepartmentIndex
    END METHOD
    
    PUBLIC METHOD SyncToModel() AS VOID
        m_oModel:cFirstName := BufferToString(cFirstNameBuffer)
        m_oModel:cLastName := BufferToString(cLastNameBuffer)
        m_oModel:cEmail := BufferToString(cEmailBuffer)
        m_oModel:cNotes := cNotesText
        m_oModel:nAge := nAgeValue
        m_oModel:lIsActive := lIsActiveValue
        m_oModel:nDepartmentIndex := nDepartmentValue
    END METHOD
    
    PUBLIC METHOD Validate() AS LOGIC
        m_oValidationErrors:Clear()
        
        LOCAL lcFirstName := BufferToString(cFirstNameBuffer) AS STRING
        LOCAL lcLastName := BufferToString(cLastNameBuffer) AS STRING
        LOCAL lcEmail := BufferToString(cEmailBuffer) AS STRING
        
        IF String.IsNullOrWhiteSpace(lcFirstName)
            m_oValidationErrors:Add("FirstName", "First name is required")
        ENDIF
        
        IF String.IsNullOrWhiteSpace(lcLastName)
            m_oValidationErrors:Add("LastName", "Last name is required")
        ENDIF
        
        IF String.IsNullOrWhiteSpace(lcEmail)
            m_oValidationErrors:Add("Email", "Email is required")
        ELSEIF !lcEmail:Contains("@")
            m_oValidationErrors:Add("Email", "Email must contain @")
        ENDIF
        
        IF nAgeValue < 0 .OR. nAgeValue > 150
            m_oValidationErrors:Add("Age", "Age must be between 0 and 150")
        ENDIF
        
        RETURN m_oValidationErrors:Count == 0
    END METHOD
    
    PUBLIC METHOD GetValidationError(tcField AS STRING) AS STRING
        LOCAL lcError AS STRING
        IF m_oValidationErrors:TryGetValue(tcField, OUT lcError)
            RETURN lcError
        ENDIF
        RETURN ""
    END METHOD
    
    PUBLIC METHOD Save() AS LOGIC
        IF !Validate()
            m_cStatusMessage := "Validation failed. Please fix errors."
            RETURN FALSE
        ENDIF
        
        SyncToModel()
        m_cStatusMessage := String.Format("Saved: {0} {1}", m_oModel:cFirstName, m_oModel:cLastName)
        RETURN TRUE
    END METHOD
    
    PUBLIC METHOD Reset() AS VOID
        m_oModel:cFirstName := ""
        m_oModel:cLastName := ""
        m_oModel:cEmail := ""
        m_oModel:nAge := 25
        m_oModel:lIsActive := TRUE
        m_oModel:nDepartmentIndex := 0
        m_oModel:cNotes := ""
        SyncFromModel()
        m_oValidationErrors:Clear()
        m_cStatusMessage := "Form reset"
    END METHOD
    
    PRIVATE METHOD CopyStringToBuffer(tcSource AS STRING, taBuffer AS BYTE[]) AS VOID
        Array.Clear(taBuffer, 0, taBuffer:Length)
        IF !String.IsNullOrEmpty(tcSource)
            LOCAL laBytes := System.Text.Encoding.UTF8:GetBytes(tcSource) AS BYTE[]
            LOCAL lnLength := Math.Min(laBytes:Length, taBuffer:Length - 1) AS INT
            Array.Copy(laBytes, taBuffer, lnLength)
        ENDIF
    END METHOD
    
    PRIVATE METHOD BufferToString(taBuffer AS BYTE[]) AS STRING
        LOCAL lnIndex := Array.IndexOf(taBuffer, (BYTE)0) AS INT
        IF lnIndex < 0
            lnIndex := taBuffer:Length
        ENDIF
        RETURN System.Text.Encoding.UTF8:GetString(taBuffer, 0, lnIndex)
    END METHOD
END CLASS

//=============================================================================
// VIEW - ImGui rendering
//=============================================================================
CLASS PersonFormView
    PRIVATE m_oViewModel AS PersonViewModel
    PRIVATE m_lShowValidation AS LOGIC
    
    CONSTRUCTOR(toViewModel AS PersonViewModel)
        m_oViewModel := toViewModel
        m_lShowValidation := FALSE
    END CONSTRUCTOR
    
    PUBLIC METHOD Render() AS VOID
        ImGui.SetNextWindowSize(Vector2{500, 550}, ImGuiCond.FirstUseEver)
        
        LOCAL llOpen := TRUE AS LOGIC
        IF ImGui.Begin("Person Form (MVC Bound)", REF llOpen, ImGuiWindowFlags.None)
            RenderForm()
            ImGui.Separator()
            RenderButtons()
            ImGui.Separator()
            RenderStatus()
            ImGui.Separator()
            RenderModelPreview()
        ENDIF
        ImGui.End()
    END METHOD
    
    PRIVATE METHOD RenderForm() AS VOID
        ImGui.Text("Personal Information")
        ImGui.Spacing()
        
        // First Name
        ImGui.AlignTextToFramePadding()
        ImGui.Text("First Name:")
        ImGui.SameLine(120)
        ImGui.SetNextItemWidth(250)
        ImGui.InputText("##FirstName", m_oViewModel:cFirstNameBuffer, (System.UInt32)m_oViewModel:cFirstNameBuffer:Length)
        RenderValidationError("FirstName")
        
        // Last Name
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Last Name:")
        ImGui.SameLine(120)
        ImGui.SetNextItemWidth(250)
        ImGui.InputText("##LastName", m_oViewModel:cLastNameBuffer, (System.UInt32)m_oViewModel:cLastNameBuffer:Length)
        RenderValidationError("LastName")
        
        // Email
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Email:")
        ImGui.SameLine(120)
        ImGui.SetNextItemWidth(250)
        ImGui.InputText("##Email", m_oViewModel:cEmailBuffer, (System.UInt32)m_oViewModel:cEmailBuffer:Length)
        RenderValidationError("Email")
        
        // Age
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Age:")
        ImGui.SameLine(120)
        ImGui.SetNextItemWidth(100)
        ImGui.InputInt("##Age", REF m_oViewModel:nAgeValue)
        RenderValidationError("Age")
        
        // Department
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Department:")
        ImGui.SameLine(120)
        ImGui.SetNextItemWidth(250)
        ImGui.Combo("##Department", REF m_oViewModel:nDepartmentValue, m_oViewModel:oDepartments, m_oViewModel:oDepartments:Length)
        
        // Active Checkbox
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Active:")
        ImGui.SameLine(120)
        ImGui.Checkbox("##IsActive", REF m_oViewModel:lIsActiveValue)
        
        // Notes
        ImGui.AlignTextToFramePadding()
        ImGui.Text("Notes:")
        ImGui.SameLine(120)
        ImGui.InputTextMultiline("##Notes", REF m_oViewModel:cNotesText, ;
            1024, Vector2{250, 80}, ImGuiInputTextFlags.None)
    END METHOD
    
    PRIVATE METHOD RenderValidationError(tcField AS STRING) AS VOID
        IF m_lShowValidation
            LOCAL lcError := m_oViewModel:GetValidationError(tcField) AS STRING
            IF !String.IsNullOrEmpty(lcError)
                ImGui.SameLine()
                ImGui.TextColored(Vector4{1.0, 0.3, 0.3, 1.0}, lcError)
            ENDIF
        ENDIF
    END METHOD
    
    PRIVATE METHOD RenderButtons() AS VOID
        ImGui.Spacing()
        
        IF ImGui.Button("Save", Vector2{80, 30})
            m_lShowValidation := TRUE
            m_oViewModel:Save()
        ENDIF
        
        ImGui.SameLine()
        
        IF ImGui.Button("Reset", Vector2{80, 30})
            m_lShowValidation := FALSE
            m_oViewModel:Reset()
        ENDIF
        
        ImGui.SameLine()
        
        IF ImGui.Button("Validate", Vector2{80, 30})
            m_lShowValidation := TRUE
            m_oViewModel:Validate()
        ENDIF
        
        ImGui.Spacing()
    END METHOD
    
    PRIVATE METHOD RenderStatus() AS VOID
        LOCAL lcStatus := m_oViewModel:cStatusMessage AS STRING
        IF !String.IsNullOrEmpty(lcStatus)
            LOCAL loColor AS Vector4
            IF m_oViewModel:lHasErrors
                loColor := Vector4{1.0, 0.5, 0.0, 1.0}
            ELSE
                loColor := Vector4{0.3, 1.0, 0.3, 1.0}
            ENDIF
            ImGui.TextColored(loColor, lcStatus)
        ENDIF
    END METHOD
    
    PRIVATE METHOD RenderModelPreview() AS VOID
        IF ImGui.CollapsingHeader("Model Data Preview", ImGuiTreeNodeFlags.DefaultOpen)
            LOCAL loModel := m_oViewModel:oModel AS PersonModel
            ImGui.BulletText(String.Format("First Name: {0}", loModel:cFirstName))
            ImGui.BulletText(String.Format("Last Name: {0}", loModel:cLastName))
            ImGui.BulletText(String.Format("Email: {0}", loModel:cEmail))
            ImGui.BulletText(String.Format("Age: {0}", loModel:nAge))
            ImGui.BulletText(String.Format("Department: {0}", m_oViewModel:oDepartments[loModel:nDepartmentIndex + 1]))
            ImGui.BulletText(String.Format("Active: {0}", IIF(loModel:lIsActive, "Yes", "No")))
            IF !String.IsNullOrEmpty(loModel:cNotes)
                ImGui.BulletText(String.Format("Notes: {0}", loModel:cNotes))
            ENDIF
        ENDIF
    END METHOD
END CLASS

//=============================================================================
// APPLICATION - Window and render loop management
//=============================================================================
CLASS ImGuiApplication
    PRIVATE m_oWindow AS IWindow
    PRIVATE m_oGL AS GL
    PRIVATE m_oImGuiController AS ImGuiController
    PRIVATE m_oInputContext AS IInputContext
    PRIVATE m_oViewModel AS PersonViewModel
    PRIVATE m_oFormView AS PersonFormView
    PRIVATE m_lFirstRender AS LOGIC

    CONSTRUCTOR()
        Logger.Write("ImGuiApplication.Constructor() starting...")
        m_lFirstRender := TRUE

        TRY
            Logger.Write("  Creating WindowOptions...")
            LOCAL loOptions := WindowOptions.Default AS WindowOptions
            loOptions:Size := Silk.NET.Maths.Vector2D<INT>{800, 600}
            loOptions:Title := "XSharp ImGui MVC Form"
            loOptions:VSync := TRUE
            Logger.Write("  WindowOptions created")

            Logger.Write("  Creating Window...")
            m_oWindow := Window.Create(loOptions)
            Logger.Write(String.Format("  Window created: {0}", m_oWindow:GetType():FullName))

            Logger.Write("  Attaching event handlers...")
            m_oWindow:Load += System.Action{ { => OnLoad() } }
            m_oWindow:Render += System.Action<DOUBLE>{ { d => OnRender(d) } }
            m_oWindow:FramebufferResize += System.Action<Silk.NET.Maths.Vector2D<INT>>{ { s => OnResize(s) } }
            m_oWindow:Closing += System.Action{ { => OnClosing() } }
            Logger.Write("  Event handlers attached")
        CATCH ex AS Exception
            Logger.LogException("ImGuiApplication.Constructor()", ex)
            THROW
        END TRY

        Logger.Write("ImGuiApplication.Constructor() completed")
    END CONSTRUCTOR

    PUBLIC METHOD Run() AS VOID
        Logger.Write("ImGuiApplication.Run() starting window loop...")
        TRY
            m_oWindow:Run()
        CATCH ex AS Exception
            Logger.LogException("ImGuiApplication.Run()", ex)
            THROW
        END TRY
        Logger.Write("ImGuiApplication.Run() completed")
    END METHOD

    PRIVATE METHOD OnLoad() AS VOID
        Logger.Write("OnLoad() starting...")
        TRY
            Logger.Write("  Creating OpenGL context...")
            m_oGL := m_oWindow:CreateOpenGL()
            Logger.Write(String.Format("  OpenGL created: {0}", m_oGL:GetType():FullName))

            Logger.Write("  Creating Input context...")
            m_oInputContext := m_oWindow:CreateInput()
            Logger.Write(String.Format("  Input created: {0}", m_oInputContext:GetType():FullName))

            Logger.Write("  Creating ImGuiController...")
            m_oImGuiController := ImGuiController{m_oGL, m_oWindow, m_oInputContext}
            Logger.Write("  ImGuiController created")

            // Initialize MVC components
            Logger.Write("  Creating PersonViewModel...")
            m_oViewModel := PersonViewModel{}
            Logger.Write("  PersonViewModel created")

            Logger.Write("  Creating PersonFormView...")
            m_oFormView := PersonFormView{m_oViewModel}
            Logger.Write("  PersonFormView created")

            // Configure ImGui style
            Logger.Write("  Configuring ImGui style...")
            ConfigureStyle()
            Logger.Write("  Style configured")

            Logger.Write("OnLoad() completed successfully")
        CATCH ex AS Exception
            Logger.LogException("OnLoad()", ex)
            THROW
        END TRY
    END METHOD

    PRIVATE METHOD ConfigureStyle() AS VOID
        LOCAL loStyle := ImGui.GetStyle() AS ImGuiStylePtr
        loStyle:WindowRounding := 5.0
        loStyle:FrameRounding := 3.0
        loStyle:FramePadding := Vector2{8, 4}
        loStyle:ItemSpacing := Vector2{8, 6}

        // Dark theme colors
        ImGui.StyleColorsDark()
    END METHOD

    PRIVATE METHOD OnRender(tnDelta AS DOUBLE) AS VOID
        TRY
            IF m_lFirstRender
                Logger.Write("OnRender() - First render frame starting...")
                m_lFirstRender := FALSE
            ENDIF

            m_oImGuiController:Update((SINGLE)tnDelta)

            m_oGL:ClearColor(0.1, 0.1, 0.15, 1.0)
            m_oGL:Clear(ClearBufferMask.ColorBufferBit)

            // Render the form
            m_oFormView:Render()

            // Render demo window for reference (optional)
            // ImGui.ShowDemoWindow()

            m_oImGuiController:Render()
        CATCH ex AS Exception
            Logger.LogException("OnRender()", ex)
            THROW
        END TRY
    END METHOD

    PRIVATE METHOD OnResize(toSize AS Silk.NET.Maths.Vector2D<INT>) AS VOID
        Logger.Write(String.Format("OnResize({0}x{1})", toSize:X, toSize:Y))
        m_oGL:Viewport(toSize)
    END METHOD

    PRIVATE METHOD OnClosing() AS VOID
        Logger.Write("OnClosing() - Cleaning up resources...")
        TRY
            m_oImGuiController:Dispose()
            m_oInputContext:Dispose()
            m_oGL:Dispose()
            Logger.Write("OnClosing() - Resources cleaned up successfully")
        CATCH ex AS Exception
            Logger.LogException("OnClosing()", ex)
        END TRY
    END METHOD
END CLASS
