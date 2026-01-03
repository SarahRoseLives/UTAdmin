class UTAdminConnection extends TcpLink;

var string Passcode;
var bool bAuthenticated;
var string ReceiveBuffer;
var Mutator OwnerMutator;

function SetPasscode(string InPasscode)
{
    Passcode = InPasscode;
}

function SetOwnerMutator(Mutator InMutator)
{
    OwnerMutator = InMutator;
}

event Opened()
{
    Super.Opened();
    Log("UTAdminConnection: Client connected");
    // Don't send welcome banner - Flutter app sends AUTH immediately
}

event ReceivedLine(string Line)
{
    Line = Repl(Line, Chr(13), "");
    Line = Repl(Line, Chr(10), "");
    
    if (Len(Line) > 0)
    {
        ProcessCommand(Line);
    }
}

function ProcessCommand(string Command)
{
    local string CommandType, Payload;
    local int SplitPos;
    
    Log("UTAdminConnection: Processing command: " $ Command);
    
    SplitPos = InStr(Command, " ");
    
    if (SplitPos != -1)
    {
        CommandType = Left(Command, SplitPos);
        Payload = Mid(Command, SplitPos + 1);
    }
    else
    {
        CommandType = Command;
        Payload = "";
    }
    
    CommandType = Caps(CommandType);
    
    Log("UTAdminConnection: CommandType=" $ CommandType $ " Payload=" $ Payload);
    
    if (CommandType == "AUTH")
    {
        HandleAuth(Payload);
    }
    else if (!bAuthenticated)
    {
        SendJSON("{\"error\": \"Not authenticated. Send AUTH <passcode>\"}");
    }
    else if (CommandType == "PING")
    {
        SendJSON("{\"status\": \"pong\"}");
    }
    else if (CommandType == "STATUS")
    {
        HandleStatus();
    }
    else if (CommandType == "PLAYERS")
    {
        HandlePlayers();
    }
    else if (CommandType == "KICK")
    {
        HandleKick(Payload);
    }
    else if (CommandType == "SAY")
    {
        HandleSay(Payload);
    }
    else if (CommandType == "CHANGEMAP")
    {
        HandleChangeMap(Payload);
    }
    else
    {
        SendJSON("{\"error\": \"Unknown command: " $ CommandType $ "\"}");
    }
}

function HandleAuth(string AttemptedPasscode)
{
    Log("UTAdminConnection: HandleAuth called. Attempted='" $ AttemptedPasscode $ "' Expected='" $ Passcode $ "'");
    
    if (AttemptedPasscode == Passcode)
    {
        bAuthenticated = true;
        SendJSON("{\"status\": \"authenticated\"}");
        Log("UTAdminConnection: Client authenticated successfully");
    }
    else
    {
        bAuthenticated = false;
        SendJSON("{\"error\": \"Invalid passcode\"}");
        Log("UTAdminConnection: Failed authentication attempt");
    }
}

function HandleStatus()
{
    local GameInfo GI;
    local string Response;
    
    GI = Level.Game;
    
    Response = "{";
    Response = Response $ "\"gametype\": \"" $ GI.GameName $ "\",";
    Response = Response $ "\"map\": \"" $ GetURLMap() $ "\",";
    Response = Response $ "\"players\": " $ GI.NumPlayers $ ",";
    Response = Response $ "\"maxplayers\": " $ GI.MaxPlayers $ ",";
    Response = Response $ "\"timelimit\": " $ GI.TimeLimit;
    Response = Response $ "}";
    
    SendJSON(Response);
}

function HandlePlayers()
{
    local Controller C;
    local PlayerController PC;
    local string Response;
    local bool bFirst;
    
    Response = "{\"players\": [";
    bFirst = true;
    
    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        PC = PlayerController(C);
        if (PC != None && PC.PlayerReplicationInfo != None)
        {
            if (!bFirst)
            {
                Response = Response $ ",";
            }
            bFirst = false;
            
            Response = Response $ "{";
            Response = Response $ "\"name\": \"" $ EscapeJSON(PC.PlayerReplicationInfo.PlayerName) $ "\",";
            Response = Response $ "\"id\": " $ PC.PlayerReplicationInfo.PlayerID $ ",";
            Response = Response $ "\"score\": " $ PC.PlayerReplicationInfo.Score $ ",";
            Response = Response $ "\"ping\": " $ PC.PlayerReplicationInfo.Ping;
            Response = Response $ "}";
        }
    }
    
    Response = Response $ "]}";
    SendJSON(Response);
}

function HandleKick(string PlayerID)
{
    local Controller C;
    local PlayerController PC;
    local int TargetID;
    
    TargetID = int(PlayerID);
    
    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        PC = PlayerController(C);
        if (PC != None && PC.PlayerReplicationInfo != None)
        {
            if (PC.PlayerReplicationInfo.PlayerID == TargetID)
            {
                PC.Destroy();
                SendJSON("{\"status\": \"Player kicked\"}");
                Log("UTAdminConnection: Kicked player ID" @ TargetID);
                return;
            }
        }
    }
    
    SendJSON("{\"error\": \"Player not found\"}");
}

function HandleSay(string Message)
{
    local Controller C;
    local PlayerController PC;
    
    // Send message to all players - ClientMessage for HUD display
    for (C = Level.ControllerList; C != None; C = C.NextController)
    {
        PC = PlayerController(C);
        if (PC != None)
        {
            // ClientMessage displays on HUD
            PC.ClientMessage("[ADMIN] " $ Message, 'Say');
        }
    }
    
    // Also log it
    Log("UTAdmin: Broadcasting message: " $ Message);
    SendJSON("{\"status\": \"Message broadcasted\"}");
}

function HandleChangeMap(string MapName)
{
    if (MapName != "")
    {
        Level.ServerTravel(MapName, false);
        SendJSON("{\"status\": \"Changing map to " $ MapName $ "\"}");
    }
    else
    {
        SendJSON("{\"error\": \"Map name required\"}");
    }
}

function SendJSON(string JSON)
{
    SendText(JSON $ Chr(13) $ Chr(10));
}

function string EscapeJSON(string Input)
{
    Input = Repl(Input, "\\", "\\\\");
    Input = Repl(Input, "\"", "\\\"");
    return Input;
}

event Closed()
{
    Log("UTAdminConnection: Client disconnected");
    Super.Closed();
    Destroy();
}

defaultproperties
{
    bAuthenticated=false
    LinkMode=MODE_Line
    ReceiveMode=RMODE_Event
}
