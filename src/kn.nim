import std/[os, net, strutils, osproc]
from looks import style, animationDot, help
from utils import startChat, ExitCodes

let args = commandLineParams()

proc main() =
  if args.len < 1:
    echo style.fgRed & style.bold & "* too few commands; use help" & style.reset
    quit(ord(ExitCodes.CLI_ERR))
  elif args[0] == "help":
    for i in help:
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
