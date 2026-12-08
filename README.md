# TankBot

Godot project to control a mini tank-bot with a camera over the Wi-Fi network.

## Tank Model

[FNK0077: Freenove Tank Robot Kit for Raspberry Pi](https://docs.freenove.com/projects/fnk0077/en/latest/index.html)

## Setup

Assemble the tank robot, as per the Freenove instructions linked above.

Download this repo and [install the server code](.botcode/README.md) in the TankBot.

After all tests are OK, turn on the TankBot (press POWER button and LOAD button) and wait for the LEDs to blink, indicating the server is ready.

Connect to the Wi-Fi hotspot with SSID `TankBot`.

If you're using a VR headset, you'll need to connect it to your PC via an OpenXR interface. For example, you can use SteamVR in Windows.

Open this project in Godot Editor v4.7.x and run the game. It will connect to the TankBot in IP `10.42.0.1`.

![TankBot interior shown in Godot Editor](.docs/TankBot-Interior-GodotEditor.png)

## Controls

You need a Gamepad or XR Controller to control the TankBot.

In a gamepad, use the left thumbstick to move the bot and right thumbstick to move your head (when not in VR).

The player will be in a 3D environment, sitting inside the tank. The TankBot camera should appear in a small screen on your right.

## License

This project itself is public domain under [The Unlicense](LICENSE.md).

Third-party components:

- The modified server code on `.botcode/` is available under [CC BY-NC-SA 3.0](.botcode/LICENSE.txt). The original code is from [Freenove](https://docs.freenove.com/projects/fnk0077/en/latest/index.html).
- The tank 3D model on `concept/Tank/Tank.glb` is available under [CC BY 4.0](http://creativecommons.org/licenses/by/4.0/). Made by Quasar on [Sketchfab](https://skfb.ly/oWGUu).

