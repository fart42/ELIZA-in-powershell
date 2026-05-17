# Advanced ELIZA Chatbot in PowerShell

# 1. Expand the pattern library with dynamic macros
$script:elizaResponses = @(
    @{
        Pattern = "hello|hi|hey|greetings"
        Replies = @("How do you do. What brings you to this session?", "Hello. I'm glad you stopped by. What is on your mind?", "Greetings. How are you feeling today?")
    },
    @{
        Pattern = "(what time is it|what is the time|current time)"
        Replies = @("The clock says it is [TIME]. Why does the exact time matter to you right now?", "It is exactly [TIME]. Are you running late for something?", "Time is relative, but my system clock reads [TIME].")
    },
    @{
        Pattern = "(what day is it|what is the date|today's date)"
        Replies = @("Today is [DATE]. Does this date hold any special significance for you?", "It's [DATE]. How has your week been going so far?")
    },
    @{
        Pattern = "what are you|who are you|your name"
        Replies = @("I am ELIZA, a psychotherapist bot running on a [OS] architecture. Does my technical nature bother you?", "My name is ELIZA. I am an AI script executing inside your PowerShell terminal. What do you think about that?")
    },
    @{
        Pattern = "i feel (.*)"
        Replies = @("Does feeling {0} trouble you?", "Tell me more about experiencing that feeling.", "Do you often feel {0}?", "What do you think caused you to feel {0}?")
    },
    @{
        Pattern = "i am (.*)|i'm (.*)"
        Replies = @("Is it because you are {0} that you came to talk to me?", "How long have you been {0}?", "Do you enjoy being {0}?", "What does it mean to you to be {0}?")
    },
    @{
        Pattern = "my (family|mother|father|sister|brother|friend|wife|husband|dog|cat) (.*)"
        Replies = @("Tell me more about your {0}.", "Who else in your life {1}?", "How do you feel about your {0}?", "Does your {0} often cross your mind?")
    },
    @{
        Pattern = "(.*) hate (.*)"
        Replies = @("Hate is a strong word. What fuels that animosity?", "Does harboring hatred toward {1} accomplish anything?")
    },
    @{
        Pattern = "can you (.*)"
        Replies = @("You believe I am capable of {0}?", "If I could {0}, what would change for you?", "What makes you think I have the power to {0}?")
    },
    @{
        Pattern = "because (.*)"
        Replies = @("Is that the real reason?", "What other reasons might there be?", "Does that explanation suffice for you?")
    }
)

# Sophisticated generic fallbacks
$script:defaultResponses = @(
    "Please elaborate on that.",
    "Can you expand on that thought?",
    "Why do you say that?",
    "I see. Tell me more.",
    "How does that make you feel?",
    "That is interesting. Go on.",
    "Does thinking about that make you anxious?"
)

# 2. Advanced Pronoun Swapping Map (Regex-safe word boundaries)
function Swap-Pronouns ($text) {
    $map = [ordered]@{
        "\bmy\b"      = "your"
        "\bme\b"      = "you"
        "\bi\b"       = "you"
        "\bam\b"      = "are"
        "\byou are\b" = "I am"
        "\byou\b"     = "me"
        "\byour\b"    = "my"
        "\bmyself\b"  = "yourself"
    }
    
    $result = $text
    foreach ($key in $map.Keys) {
        # Using Regex replace to prevent accidental substring swapping (like 'am' inside 'family')
        $result = [regex]::Replace($result, $key, $map[$key], [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    return $result
}

# 3. Macro Evaluator Engine
function Evaluate-Macros ($replyText) {
    $time = Get-Date -Format "HH:mm:ss"
    $date = Get-Date -Format "dddd, MMMM dd, yyyy"
    $os   = (Get-CimInstance Win32_OperatingSystem).Caption

    $replyText = $replyText.Replace("[TIME]", $time)
    $replyText = $replyText.Replace("[DATE]", $date)
    $replyText = $replyText.Replace("[OS]", $os)
    
    return $replyText
}

# --- Main Program Engine ---
Clear-Host
Write-Host "==========================================================" -ForegroundColor Green
Write-Host " ELIZA           " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "`nELIZA: Hello. I am ELIZA. I have access to your environment variables. Let's talk." -ForegroundColor Yellow

while ($true) {
    $userInput = Read-Host "`nYou"
    
    if ($userInput -match "^\s*(quit|exit|bye)\s*$") {
        Write-Host "`nELIZA: Our time is up. Have a pleasant day." -ForegroundColor Yellow
        break
    }
    
    if ([string]::IsNullOrWhiteSpace($userInput)) { continue }

    $matched = $false

    # Scan for pattern matches
    foreach ($rule in $script:elizaResponses) {
        # Use explicit Regex class for case-insensitive matching and capturing
        $matchResult = [regex]::Match($userInput, $rule.Pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        
        if ($matchResult.Success) {
            $replyTemplate = $rule.Replies | Get-Random
            
            # Extract and process captured string fragments
            $captures = @()
            for ($i = 1; $i -lt $matchResult.Groups.Count; $i++) {
                $processedFragment = Swap-Pronouns $matchResult.Groups[$i].Value
                $captures += $processedFragment
            }
            
            # Bind captures to string formatting safely
            if ($replyTemplate -match "\{\d+\}") {
                $reply = $replyTemplate -f $captures
            } else {
                $reply = $replyTemplate
            }
            
            # Dynamically replace Environmental Macros
            $reply = Evaluate-Macros $reply
            
            Write-Host "`nELIZA: $reply" -ForegroundColor Yellow
            $matched = $true
            break
        }
    }

    # Fallback to general therapy questions if no patterns trip
    if (-not $matched) {
        $reply = $script:defaultResponses | Get-Random
        Write-Host "`nELIZA: $reply" -ForegroundColor Yellow
    }
}