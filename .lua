local plr = game.Players.LocalPlayer
local leaderstats = plr:WaitForChild("leaderstats")
local XP = plr:WaitForChild("XP")
local Level = leaderstats:WaitForChild("Level")
local strength = leaderstats:WaitForChild("strength")
local QuestReps = plr:WaitForChild("QuestReps")
local CurrentQuest = plr:WaitForChild("CurrentQuest")
local questui = plr:WaitForChild("PlayerGui"):WaitForChild("QuestUI")
local lvltext = questui.XP
local LevelStatus = questui.Level
local Textlabel = questui.QuestFrame.Titel
local Textlabel2 = questui.QuestFrame.Reward
local dgui = plr.PlayerGui:WaitForChild("DialogueUI")
local diabox = dgui.Frame
local diatext = dgui.Frame.DialogueBox.Sentence
local QuestButton = dgui.Frame.Frame:WaitForChild("Questbutton")
local ts = game:GetService("TweenService")
local ti = TweenInfo.new(.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local QuestData = {
    ["Touch three Parts"] = {Reps = 3, Reward = 100}
}
local LevelData = {
    [1] = {MaxXP = 100, Boost = 1.2},
    [2] = {MaxXP = 200, Boost = 1.3},
    [3] = {MaxXP = 400, Boost = 1.5},
    [4] = {MaxXP = 800, Boost = 1.6},
    [5] = {MaxXP = 1600, Boost = 1.8},
}
local activequest = false
local function findMaxXp()
    return LevelData[Level.Value + 1] and LevelData[Level.Value + 1].MaxXP or math.huge
end
local function updateleveltext()
    lvltext.Text = XP.Value .. "/" .. findMaxXp() .. " XP"
end
local function updatelevestatusltext()
    LevelStatus.Text = "Level " .. Level.Value
end
local function UpdateStrength()
    if LevelData[Level.Value] then
        strength.Value *= LevelData[Level.Value].Boost
    end
end
local function levelup()
    Level.Value += 1
    UpdateStrength()
    updateleveltext()
    updatelevestatusltext()
end
local function AddXP(amount)
    XP.Value += amount
    updateleveltext()
    if XP.Value >= findMaxXp() then
        XP.Value = 0
        levelup()
    end
end
local function ActivateQuest(Quest)
    if not activequest then
        activequest = true
        CurrentQuest.Value = Quest
        questui.QuestFrame.Visible = true
        Textlabel.Text = Quest .. ": " .. QuestReps.Value .. "/" .. QuestData[CurrentQuest.Value].Reps
        Textlabel2.Text = "Reward: " .. QuestData[CurrentQuest.Value].Reward .. " XP"
    end 
end
local function DeactivateQuest()
    if activequest then
        activequest = false
        CurrentQuest.Value = ""
        QuestReps.Value = 0
        questui.QuestFrame.Visible = false
    end 
end
local function AddQuestProgress()
    if activequest then
        QuestReps.Value += 1
        Textlabel.Text = CurrentQuest.Value .. ": " .. QuestReps.Value .. "/" .. QuestData[CurrentQuest.Value].Reps
        if QuestReps.Value >= QuestData[CurrentQuest.Value].Reps then
            AddXP(QuestData[CurrentQuest.Value].Reward)
            DeactivateQuest()
        end
    end
end
local function openDialogue()
    diabox.Size = UDim2.new(0,0,0,0)
    diabox.Visible = true
    ts:Create(diabox, ti, {Size = UDim2.new(0.512,0,0.21,0)}):Play()
    ts:Create(diabox.DialogueBox, ti, {BackgroundTransparency = 0.3}):Play()
    for _, v in ipairs(diabox:GetDescendants()) do
        if v:IsA("TextLabel") then
            ts:Create(v, ti, {BackgroundTransparency = 1, TextTransparency = 0}):Play()
        elseif v:IsA("TextButton") then
            ts:Create(v, ti, {BackgroundTransparency = 0.3, TextTransparency = 0}):Play()                   
        end
    end
    task.wait(.5)
end
local function closeDialogue()
    ts:Create(diabox, ti, {Size = UDim2.new(0.17,0,0.07,0)}):Play()
    for _, v in ipairs(diabox:GetDescendants()) do
        if v:IsA("Frame") then
            ts:Create(v, ti, {BackgroundTransparency = 1}):Play()
        elseif v:IsA("TextLabel") then
            ts:Create(v, ti, {BackgroundTransparency = 1, TextTransparency = 1}):Play()
        elseif v:IsA("TextButton") then
            ts:Create(v, ti, {BackgroundTransparency = 1, TextTransparency = 1}):Play()                 
        end
    end
    task.wait(0.3)
    diabox.Visible = false
    diatext.Text = ""
end
local function writeText(text, Interval)
    diatext.Text = ""
    for _, letter in pairs(string.split(text, "")) do
        diatext.Text ..= letter
        task.wait(Interval)
    end
    task.wait(1)
end
local function ActivateDialogue(text, Interval)
    openDialogue()
    writeText(text, Interval)
end
local function ContinueDialogue(text, Interval)
    writeText(text, Interval)
    closeDialogue()
end
local db = false
game.Workspace.TalkToNpc.Part.ProximityPrompt.Triggered:Connect(function(player)
    if player == plr then
        ActivateDialogue("What can I do for you?", 0.01)
        QuestButton.MouseButton1Up:Connect(function()
            if not db then
                db = true
                for _, v in ipairs(game.ReplicatedStorage:GetChildren()) do
                    if v:IsA("Part") and v.Name == "Quest" then
                        v.Parent = workspace
                    end
                end
                ActivateQuest("Touch three Parts")  
                task.wait(.1)
                ContinueDialogue("Have fun!", 0.01)
                db = false
                for _, v in ipairs(game.Workspace:GetChildren()) do
                    if v:IsA("Part") and v.Name == "Quest" then
                        local touched = false
                        v.Touched:Connect(function(hit)
                            if touched then return end
                            if hit.Parent == plr.Character then
                                touched = true
                                AddQuestProgress()
                                v.Parent = game.ReplicatedStorage
                                touched = false
                            end
                        end)
                    end
                end
            end
        end)    
    end
end)
for i = 1, 20 do
    local dummyPart = Instance.new("Part")
    dummyPart.Name = "Quest"
    dummyPart.Size = Vector3.new(2,2,2)
    dummyPart.Position = Vector3.new(i * 3, 2, 0)
    dummyPart.Anchored = true
    dummyPart.Parent = game.ReplicatedStorage
end
local function dummyLevelGain()
    while true do
        task.wait(5)
        AddXP(25)
    end
end
task.spawn(dummyLevelGain)
local function questAutoStarter()
    while true do
        task.wait(10)
        if not activequest then
            ActivateQuest("Touch three Parts")
        end
    end
end
task.spawn(questAutoStarter)
local function xpDisplayUpdater()
    while true do
        task.wait(1)
        updateleveltext()
        updatelevestatusltext()
    end
end
task.spawn(xpDisplayUpdater)
local function dialogueTestLoop()
    while true do
        task.wait(30)
        ActivateDialogue("Hello again!",0.05)
        ContinueDialogue("See you later!",0.05)
    end
end
task.spawn(dialogueTestLoop)
local function randomQuestProgress()
    while true do
        task.wait(15)
        if activequest then
            AddQuestProgress()
        end
    end
end
task.spawn(randomQuestProgress)
local function fakeStrengthGain()
    while true do
        task.wait(20)
        UpdateStrength()
    end
end
task.spawn(fakeStrengthGain)
local function idleUIFlicker()
    while true do
        task.wait(12)
        lvltext.TextTransparency = 0.5
        task.wait(0.5)
        lvltext.TextTransparency = 0
    end
end
task.spawn(idleUIFlicker)
local function resetQuestRandomly()
    while true do
        task.wait(40)
        if activequest then
            DeactivateQuest()
        end
    end
end
task.spawn(resetQuestRandomly)
local function spamXP()
    for i=1,10 do
        task.wait(2)
        AddXP(10)
    end
end
task.spawn(spamXP)
