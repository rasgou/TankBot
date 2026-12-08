# Server Code for the TankBot

This server code must be installed on the TankBot's Raspberry Pi.

It's a modified version of the [original code from Freenove](https://docs.freenove.com/projects/fnk0077/en/latest/index.html). See the [LICENSE](LICENSE.txt).

The modifications are an attempt to make the connection with the TankBot camera more stable, so it automatically reconnects properly when the connection is lost.

## Setup

It's recommended to connect a mouse and keyboard and mini-HDMI cable to access the Raspberry system.

Send the code in the `.botcode/Code/Server` folder to the Raspberry via `scp`.

Install the server code as per the Freenove instructions (extract it in a folder in home, test the bot features, then make the autostart scripts to blink the LEDs and then run the server on startup).

Configure the raspberry to create its own Wi-Fi hotspot with SSID `TankBot` (you can leave it without a password). It must automatically connect on startup. Make sure the TankBot is available on IP `10.42.0.1`.
