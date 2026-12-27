<div align="center">
  <img src="./assets/icon.png" alt="ProMotionLock120 Icon" width="144" />

  <h1>ProMotionLock120</h1>

  <p><strong>Lock the ProMotion Display to always run at 120Hz.</strong></p>

  <p>
    <img src="https://img.shields.io/badge/iOS-15.0%2B-black?style=flat-square&logo=apple&logoColor=white" alt="iOS 15.0 or later" />
    <a href="LICENSE">
      <img src="https://img.shields.io/github/license/NotDarkn/ProMotionLock120?style=flat-square" alt="MIT license" />
    </a>
    <a href="https://discord.gg/ER8saRhYpg">
      <img src="https://img.shields.io/discord/892067098233282600?color=5865F2&label=Discord&logo=discord&logoColor=white&style=flat-square" alt="Discord" />
    </a>
  </p>
</div>

---

> [!IMPORTANT]
> This project is **entirely coded with AI.** Although I test and review the work to ensure that it works as intended, I want **you** to understand that this project was **not** developed by me, but rather **by GPT-6.3 Astra**. Please feel free to avoid this project if you are against AI. If you wish to improve upon the project, pull requests are always open.

## Purpose
**ProMotionLock120** was developed to resolve display artifacts related to the ProMotion display where going to a lower refresh rate (_e.g. 60Hz_) would result in the screen artifacting at certain points of the screen (_see comparison below_). This was done through **making the screen always run at 120Hz.**<sup>*</sup>

<sup>* Confirmed through using [TrollSpeed](https://github.com/Lessica/TrollSpeed) to display screen FPS.</sup>
| <img src="./assets/disabled.webp" width="400"/> | <img src="./assets/enabled.webp" width="400"/> |
| :---: | :---: |
| Without ProMotionLock120 | With ProMotionLock120<sup>**</sup> |

<sup>** Also tested with videos, PiP, background video, and other static screens such as the Safari Home Page.</sup>

## Compatibility
> [!WARNING]
> Testing was primarily done on an **iPad Pro 10.5-inch running iPadOS 17.7.11** with Dopamine. Compatibility is not guaranteed.
- **iOS**: 15.0 and later.
- **Hardware**: Devices with a ProMotion (120Hz) Display.
- **Jailbreak**: Rootless only, Rootful is not supported.

## How It Works
**ProMotionLock120** works by constantly rendering a transparent 1×1 pixel Metal surface within SpringBoard at 120 FPS<sup>1</sup>. This encourages ProMotion to maintain a 120 Hz refresh rate, even when the screen is idle, preventing display artifacts related to lower refresh rates. When the display is off, rendering is automatically paused, then resumed when the display is awake.<sup>2</sup>

<sup>1. Being a 1x1 pixel keeps heat and battery consumption to a minimum, but there will still be an impact always running at 120Hz.</sup><br />
<sup>2. Keep in mind that it may take a few seconds after wakeup for it to reactivate.</sup>

## Regarding AI
My device was experiencing display artifacts for a while. I don't plan on making iOS tweaks, and I don't code with Objective-C, so AI was used to develop a tweak for my issue. I hope with releasing this, it can be a solution for others that experience this niche issue, but I also want to make it **VERY** clear that I am not an iOS tweak developer and that this was developed entirely with AI.

## License
**ProMotionLock120** is licensed under the [MIT License](LICENSE).
