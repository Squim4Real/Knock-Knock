import std/[net, osproc]
from looks import style

type ExitCodes* = enum
  CLI_ERR = 1,
  SOC_ERR = 2

proc startChat*(client: Socket) =
  var log: seq[string]

  while true:
    discard execCmd("clear")
    for i in log:
      echo i

    stdout.write("Send a Message [" & style.fgRed & "Quit: +q" & style.reset & ", " & style.fgGreen & "Reload: +r" & style.reset & "] >>> ")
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
