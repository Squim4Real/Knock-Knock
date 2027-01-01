# 1 imports
import std/[os, net, strutils, osproc]


# 2 field definitions
let args = commandLineParams()

type ExitCodes = enum
  CLI_ERR = 1,
  SOC_ERR = 2,

let style = (
  # Reset
  reset: "\e[0m",

  # Foreground colors
  fgBlack: "\e[30m",
  fgRed: "\e[31m",
  fgGreen: "\e[32m",
  fgYellow: "\e[33m",
  fgBlue: "\e[34m",
  fgMagenta: "\e[35m",
  fgCyan: "\e[36m",
  fgWhite: "\e[37m",

  # Bright foreground colors
  fgBrightBlack: "\e[90m",
  fgBrightRed: "\e[91m",
  fgBrightGreen: "\e[92m",
  fgBrightYellow: "\e[93m",
  fgBrightBlue: "\e[94m",
  fgBrightMagenta: "\e[95m",
  fgBrightCyan: "\e[96m",
  fgBrightWhite: "\e[97m",

  # Background colors
  bgBlack: "\e[40m",
  bgRed: "\e[41m",
  bgGreen: "\e[42m",
  bgYellow: "\e[43m",
  bgBlue: "\e[44m",
  bgMagenta: "\e[45m",
  bgCyan: "\e[46m",
  bgWhite: "\e[47m",

  # Bright background colors
  bgBrightBlack: "\e[100m",
  bgBrightRed: "\e[101m",
  bgBrightGreen: "\e[102m",
  bgBrightYellow: "\e[103m",
  bgBrightBlue: "\e[104m",
  bgBrightMagenta: "\e[105m",
  bgBrightCyan: "\e[106m",
  bgBrightWhite: "\e[107m",

  # Text formatting
  bold: "\e[1m",
  dim: "\e[2m",
  italic: "\e[3m",
  underline: "\e[4m",
  slowBlink: "\e[5m",
  rapidBlink: "\e[6m",
  reverse: "\e[7m",
  hidden: "\e[8m",
  strikethrough: "\e[9m",

  # Formatting resets
  resetBoldDim: "\e[22m",
  resetItalic: "\e[23m",
  resetUnderline: "\e[24m",
  resetBlink: "\e[25m",
  resetReverse: "\e[27m",
  resetHidden: "\e[28m",
  resetStrikethrough: "\e[29m",
  resetFg: "\e[39m",
  resetBg: "\e[49m",

  # Cursor movement
  cursorHome: "\e[H",
  cursorUp: "\e[1A",
  cursorDown: "\e[1B",
  cursorRight: "\e[1C",
  cursorLeft: "\e[1D",
  cursorHide: "\e[?25l",
  cursorShow: "\e[?25h",
  cursorSave: "\e[s",
  cursorRestore: "\e[u",

  # Screen controls
  clearScreen: "\e[2J",
  clearScreenDown: "\e[0J",
  clearScreenUp: "\e[1J",
  clearLine: "\e[2K",
  clearLineRight: "\e[0K",
  clearLineLeft: "\e[1K",

  # Scrolling
  scrollUp: "\e[S",
  scrollDown: "\e[T"
)
  
let HELP: seq[string] = @[
  "Knock Knock!🚪 - kn <command> <argument>",
  "      ──────────────────────",
  style.italic & "       Talk to your roommate" & style.reset,
  "",
  "- " & style.fgYellow & style.italic & "commands:" & style.reset,
  "  * " & style.fgBlue & "party" & style.reset & " | make a party and wait for a roomate",
  "  * " & style.fgBlue & "join" & style.reset & "  | find a roommate's party and join it",
  "  * " & style.fgBlue & "help" & style.reset & "  | show this help",
  "",

  style.underline & style.italic & "* tip: when joining or having a joined roommate, you need to keep reloading with '+r' in the prompt to see if they send any messages or have quit" & style.reset,
]


# 3 function definintions
proc animationDot(color: string) =
  sleep(500)
  stdout.write(color & ".")
  stdout.flushFile()
  sleep(500)
  stdout.write(color & ".")
  stdout.flushFile()
  sleep(500)
  stdout.write(color & "." & style.reset)
  stdout.flushFile()
  sleep(500)

proc startChat(client: Socket) =
  var log: seq[string]

  while true:
    discard execCmd("clear")
    for i in log:
      echo i

    stdout.write("Send a Message ["  & style.fgRed & "Quit: +q" & style.fgRed & ", " & style.fgGreen & "Reload: +r" & style.reset & "] >>> ")
    let message = stdin.readLine()

    if message == "+q":
      client.send("+q\n")
      break

    if message != "+r":
      log.add(style.bgWhite & style.fgBlack & "you" & style.reset & " " & message)
      client.send(message & "\n")

    try:
      let msg = client.recvLine(timeout = 500)

      if msg == "+q":
        echo style.fgYellow & "* Roommate has Left..." & style.reset
        break

      log.add(style.bgBlue & "roommate" & style.reset & " " & msg)
    except TimeoutError:
      discard


# 4 main program
proc main() =
  if args.len < 1:
    echo style.fgRed & style.bold & "* too few commands; use help" & style.reset
    quit(ord(ExitCodes.CLI_ERR))
  elif args[0] == "help":
    for i in HELP:
      echo i
  elif args[0] == "party":
    stdout.write(style.fgYellow & "* IP Adress to use?: " & style.reset)
    let ip = stdin.readLine()
    stdout.write(style.fgYellow & "* Port to use?: " & style.reset)
    let port = stdin.readLine()

    var server = newSocket()

    try:
      server.bindAddr(Port(parseInt(port)), ip)
    except CatchableError as err:
      echo style.fgRed & style.bold & "* something went wrong while making the party; ", err.msg & style.reset
      quit(ord(ExitCodes.SOC_ERR))

    server.listen()
    stdout.write style.fgYellow & "* Knocking for a Roommate" & style.reset
    animationDot(style.fgYellow)
    stdout.write("\n")
    var client: Socket
    server.accept(client)
    stdout.write style.fgYellow & "* Roommate Entered" & style.reset
    animationDot(style.fgYellow)

    discard execCmd("clear")
    startChat(client)

    client.close()
    server.close()
  elif args[0] == "join":
    stdout.write(style.fgYellow & "* Party's IP Adress?: " & style.reset)
    let ip = stdin.readLine()
    stdout.write(style.fgYellow & "* Party's Port Number?: " & style.reset)
    let port = stdin.readLine()

    var client = newSocket()
    echo style.fgYellow & "* Looking for your Roommate..." & style.reset

    try:
      client.connect(ip, Port(parseInt(port)))
    except CatchableError as err:
      echo style.fgRed & style.bold & "* Couldn't find your Roommate; ", err.msg & style.reset
      quit(ord(ExitCodes.SOC_ERR))

    stdout.write style.fgYellow & "* Roommate Found!" & style.reset
    animationDot(style.fgYellow)
  
    discard execCmd("clear")
    startChat(client)
    client.close()
  else:
    echo style.fgRed & style.bold & "* command is not known; use help" & style.reset
    quit(ord(ExitCodes.CLI_ERR))

main()
