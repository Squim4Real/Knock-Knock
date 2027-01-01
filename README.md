# Knock-Knock!🚪
this project is not intended for actual use, it's a fun side quest for me

## Requirments
- git
- nim (latest version)
- nimble (latest version)
- Unix like operating system (bsd, linux, darwin, etc)
- this will not work on windows

## How to Install
- use git to clone this repository, or have the source code atleast
- go to the project directory and run `nimble build`
- move the binary (that would be `kn`) to your path
- you can also use it with `./kn` but as long as your the same dir as the binary

## Usage
- you can use the party command to host a party
  - enter ip address for the socket and the port
- then use join to join a party, enter it's ip address and port as well
- if connection is established you would get a prompt to send messages, reload the interface with +r ALWAYS
- if you want to quit use +q, and the other end should simply reload to know that you quited, so the connection would die
- use help command for help

## Todos
- [ ] Modulize knock knock into mutliuple files
- [ ] Make a repeating dot animation, to repeat till the waiting task is done
- [ ] Make the input in prompt be concurrent so that Knock Knock updates dynamicly without +r action
- [ ] Fix Knock Knock's messages be always ordered in both ends and never disorganized
- [ ] Handle unexpected disconnects that avoid using +q action (network failure, device shutting down)
      so that the other end won't wait for a response infinetly
