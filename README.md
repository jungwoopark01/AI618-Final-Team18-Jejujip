# Interactive Video Studio

**Human-Friendly Motion Graphics and Asset Tool — Editability Before Realism for Novice Generative Video Authoring**

AI618 · Team 18 Jeju-jip · Graduate School of AI, KAIST

Debjyoti Mondal, Jaehyuk Kim, Jungwoo Park, Junhyeong Park

![Mode A turns a perfume animation into a video. Mode B turns a child’s edited position into a jump.](assets/fig1_teaser.png)

*Figure 1 from the paper. (a) The creator animates a drop, perfume bottle, and ribbon in a 2D preview. (b) The creator moves the child upward in a keyframe to add a jump.*

Interactive Video Studio lets creators check motion and timing before generating a video. Edit a path on a 2D canvas or move a subject in a storyboard, replay the preview, then choose **Approve & Render** to generate the video. Both workflows support undo, redo, autosave, side-by-side comparison, and MP4 and GIF downloads.

| Workflow | Edit | Preview | Render |
| --- | --- | --- | --- |
| **Mode A · Motion graphics** | Draw a path, adjust Bézier handles and easing, trim layers, or ask the Motion Agent to edit a scene. | Play the 2D canvas or a sandboxed JavaScript scene. | Send the preview clip to a video-to-video (V2V) model. Adjust **Structure strength** to control how closely it follows the input. |
| **Mode B · Keyframes** | Move a subject, edit a region, insert an intermediate frame, or retime an anchor. | Choose **Rebuild draft** to crossfade between keyframes at their assigned times. | Generate image-to-video (I2V) transitions between selected anchors and stitch them into a clip. |

## Quick start

We recommend Python 3.11 and a modern browser. Install FFmpeg with both `ffmpeg` and `ffprobe` on your `PATH`. From the repository root, run the following commands in a Bash shell.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
IVS_HOST=127.0.0.1 ./run.sh --mock
```

Open [http://localhost:8080](http://localhost:8080). Mock mode selects local stand-ins for the four model slots. You can try both workflows without a GPU or API keys.

- **Try Mode A.** Open **Sun & Character** in **Projects**, select the Sun layer, drag its path handles with **Shape**, and replay the motion.
- **Try Mode B.** Outside Study Mode, switch to Mode B and choose **New storyboard** in the agent bar. Enter a brief to generate a sequence. Select a subject, drag it with **Move**, click **Update selected frame**, then adjust its time anchor and rebuild the draft.

> **Demo assets.** This repository omits the original media for the Orvelle and family demos. To reproduce the Mode B study presets, place the original images in `InteractiveVideoStudio/assets/kf/` and thumbnails in `InteractiveVideoStudio/assets/thumb/` before starting the server. Without them, use **New storyboard** to try the workflow with a fresh example.

## Model providers

For cloud models, copy [`.env.example`](.env.example) to `.env` in the repository root if you do not already have one. Set `GEMINI_API_KEY` for the agents and keyframe images and `FAL_KEY` for video generation. Git ignores `.env`. Cloud requests can incur charges.

Start with `IVS_HOST=127.0.0.1 ./run.sh` and open **Project → AI models** to check the active providers. The studies used the cloud stack. The local models were used for offline checks. Without a key, the corresponding slots select local models when available and otherwise use mocks.

| Slot | Cloud default | Local alternative |
| --- | --- | --- |
| Mode A Motion Agent | Gemini Flash-Lite (`gemini-3.5-flash-lite`) | Qwen2.5-Coder-7B-Instruct |
| Mode B keyframe generation and editing | Gemini Image (Nano Banana 3, `gemini-nano-banana-3`) | FLUX.2-klein-4B |
| Mode A V2V | Wan 2.2 at 480p, with Kling Pro available | Wan2.1-VACE-1.3B |
| Mode B I2V | LTX-2.5 Fast, generated at 720p and stitched at 480p | Wan2.1-VACE-1.3B |

The Mode B **Edit keyframes** prompt agent and the study's Gemini subject detector require a Gemini key independently of the four slots, including in mock mode. Direct manipulation and crossfade previews work without these services.

For a subject move, the backend fills the original area, pastes the subject at the requested position, and blends the model output over the affected areas. Gemini uses the current frame for moves and region edits. With **Keep character identity** enabled, an ordinary full-frame update can also use the previous frame. Intermediate frame generation uses both neighbors when available.

### Configuration

| Environment variable | Purpose |
| --- | --- |
| `IVS_HOST`, `IVS_PORT` | Set these in the shell. The launch script defaults to `0.0.0.0` and port `8080`. The quick start binds to the local machine. |
| `IVS_DATA_DIR` | Project and study storage. Defaults to `data/` in the repository. |
| `IVS_HF_CACHE` | Cache for local weights. Defaults to `HF_HOME` when set, then `~/.cache/huggingface`. |
| `IVS_LOCAL_LLM_DEVICE`, `IVS_LOCAL_FLUX_DEVICE`, `IVS_LOCAL_VACE_DEVICE` | All default to the first visible GPU (`cuda:0`). Assign separate devices if the models exceed your GPU memory. |
| `IVS_FAL_MAX_I2V_SEGMENTS` | Maximum number of LTX transitions per render. Defaults to `3`. |
| `IVS_FAL_V2V_RESOLUTION`, `IVS_FAL_I2V_RESOLUTION` | Wan and LTX Fast request resolutions. Defaults are `480p` and `720p`, respectively. |

With five keyframes, the default LTX limit selects frames **1, 2, 4, and 5**. Set `IVS_FAL_MAX_I2V_SEGMENTS=4` to include all five in that render. This limit controls API calls within one render. Study Mode separately counts full renders per trial.

See [provider defaults](backend/config.py), [LTX anchor selection](backend/providers/fal_video.py), and [Gemini keyframe editing](backend/providers/gemini_keyframe.py).

## Studies reported in the paper

The same eight novices (P01–P08) completed both studies. In each controlled study, each participant tried both conditions on matched tasks with the same cloud models, target guides, preview controls, and a budget of **three full renders per trial**.

- **Baseline (Prompt-Only)** locked direct canvas, inspector, and timeline editing. Participants used the Motion Agent in Mode A or the Keyframe Agent in Mode B.
- **Ours (Direct Visual + Agent)** enabled direct controls alongside the same agent. Both conditions required approval before video generation.

| Mode | Tasks | Participants and trials | Goal |
| --- | --- | --- | --- |
| A · controlled | T1a Rising Sun Arc / T1b Sky Lantern Drift | 8 participants, 16 trials | Match the target path and timing on a 5-second clip. |
| A · open-ended | T2 Solar Energy Explainer | 3 participants (P01–P03), 3 trials, Ours only | Create a 6-second explainer showing sunlight charging a battery through a solar panel. |
| B · controlled | T3 Kite Day Reframe / T4 First Steps Reframe | 8 participants, 16 trials | Reposition the subject in keyframe 4 of a 7-second, five-frame storyboard and retime it from 3.8 to 5.2 seconds. |

**Mode A.** Each participant completed T1a and T1b, one per condition. P01 and P03 used Ours for T1a and Baseline for T1b. P02 had the reverse assignment. Only P01–P03 also completed T2. P01 and P02 combined prompts with direct edits. P03 used prompts alone. Appendix Table A3 lists all 16 T1 trials and all three T2 trials.

**Mode B.** Everyone completed T3 first and T4 second. Four participants used Baseline first (AB) and four used Ours first (BA). Participants could finish after checking the crossfade preview. Seven of eight completed both trials without a full video render.

### Scoring and results

Accuracy was measured on the **editor previews**. The studies did not establish how closely the generated videos preserved those edits.

- **T1** samples the trajectory at 25 evenly spaced times. Timing error is the mean absolute error of the start and end times. A pass requires path RMSE ≤ 8.5% and timing error ≤ 0.50 s.
- **T3 and T4** use Gemini to locate the subject in the edited fourth keyframe. Position error is the Euclidean distance between subject and target centers, with x and y expressed as percentages of image width and height. The targets are (70.0%, 54.0%) for T3 and (80.0%, 55.4%) for T4. A pass requires position error ≤ 8% and an anchor within 0.25 s of 5.2 s.

The table summarizes the paired results in Tables 3 and 4 of the paper. Each column reports a condition mean across eight participants.

| Measure | Mode A Baseline | Mode A Ours | Mode B Baseline | Mode B Ours |
| --- | ---: | ---: | ---: | ---: |
| Spatial error (A path RMSE, B position error) | 9.17% | 2.63% | 4.33% | 0.92% |
| Timing error (s) | 0.28 | 0.07 | 0.00 | 0.00 |
| Active editing time (s) | 412.9 | 438.9 | 50.1 | 45.9 |
| NASA-TLX workload (0–100) | 43.8 | 20.4 | 42.7 | 12.6 |
| Creativity Support Index, four-item mean (1–7) | 4.00 | 5.94 | 4.41 | 6.28 |
| Perceived control (1–7) | 3.63 | 6.13 | 4.12 | 5.75 |
| Creative ownership (1–7) | 3.75 | 5.38 | 3.88 | 5.12 |
| System Usability Scale (0–100) | 67.8 | 76.9 | 72.2 | 82.8 |

All eight Mode B participants set the 5.2-second anchor exactly and met the combined criterion in both conditions. A separate, stricter check of **position error ≤ 2%** distinguished Baseline (0/8) from Ours (8/8).

Participants made more edits and reported lower workload with direct controls. Neither study found a significant difference in active editing time. The usability increase reached the .05 significance threshold in Mode B (*p* = .005) and fell just short in Mode A (*p* = .0502).

## Running a study session

1. Check **Project → AI models** and the required media, then open **Project → Study → Start Trial**.
2. Enter a participant ID, order, condition, task, and render budget. Reuse the same participant ID across trials. Select the task and condition manually. For Mode B, run T3 then T4. Use Baseline then Ours for AB, and Ours then Baseline for BA. The order field records the assignment.
3. Choose **Start Study Trial**. Open **Brief** in the study banner to review the task, then return to **Home** to edit and preview. Use **Approve & Render** when a full render is needed.
4. Select **Finish & Survey** to record NASA-TLX, four CSI items, control, ownership, ten SUS items, and debrief notes. Choose **Submit Trial & Save Data**.
5. After the final trial, the paper's protocol calls for a 5–10 minute interview about corrections, drift, recovery, and render decisions.

### Exporting and interpreting data

Open **Project → Study → Sessions & Export** for trial summaries (`/api/study/export.csv`), event logs (`/api/study/events.csv`), or full records (`/api/study/export.json`). The default storage locations are `data/study/trials.json` and `data/projects/study_tr_*/`. Keep participant records and debrief notes out of version control.

- Pair completed Baseline and Ours trials by participant for T1a/T1b and, separately, for T3/T4. Analyze T2 separately. The paper used two-sided paired *t*-tests and Cohen's *d*<sub>z</sub> for eight complete pairs with nonzero variance in the differences.
- Use the trial CSV’s `task_code` column for the paper labels (T1a, T1b, T2, T3, T4). The export preserves each recorded `task_id` and the existing `bt1_*` column names for compatibility with analysis scripts.
- Compute active editing seconds as `elapsed_s - total_render_latency_ms / 1000`. For both modes, the CSV stores timing error and combined success in `t1_timing_err_s` and `t1_success`. For T3 and T4, check `bt1_pos_err_pct`, `bt1_frame_t`, and `bt1_eval_error` before interpreting a score.

This repository includes the [task definitions and scoring code](backend/study.py) and [export endpoints](backend/routers/study.py). The original trial logs and paper analysis scripts are not included. The reported results above come from the paper.

## Tests

Run these commands from the activated virtual environment. The full browser workflow needs the original demo media described above.

```bash
python -m pytest -q tests/test_api.py
python -m playwright install chromium
python -m pytest -q tests/test_e2e.py
```

The API tests cover all five study presets and check the T3 and T4 scoring thresholds with simulated subject detection. The [optional GPU check](tests/verify_gpu_models.py) downloads model weights and runs live inference on the configured devices.
