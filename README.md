# Audio Classification: Speech, Music and Noise (MATLAB)

A MATLAB system that classifies a 3-second audio clip as **speech**, **music** or **noise**.
It combines digital filtering, short-time features, pitch detection and MFCCs with a small neural network, and tests how well the classifier holds up under Gaussian, Rayleigh and Nakagami-m noise.

Semester project for the **Signals and Systems Lab** (Fall 2026), NUST CEME.

## Results at a glance

| Measure | Result |
| --- | --- |
| Clean test accuracy (seed 1) | **93.3%** (126 of 135 test clips) |
| Test accuracy over 3 random splits | 94.8% mean, 1.5% standard deviation |
| Speech precision / recall | 1.00 / 1.00 |
| Accuracy at 20 dB SNR (any noise model) | 81 to 83% |
| Accuracy at 0 dB SNR (any noise model) | 35 to 37% (chance level is 33%) |
| Pitch accuracy on noisy speech, autocorrelation vs cepstrum | 83% vs 50% at 20 dB, 46% vs 15% at 0 dB |

Accuracy under noise (test clips only, classifier trained on clean audio):

| Noise model | 20 dB | 10 dB | 5 dB | 0 dB |
| --- | --- | --- | --- | --- |
| Gaussian | 81.5 | 55.6 | 48.9 | 36.3 |
| Rayleigh | 82.2 | 55.6 | 48.9 | 34.8 |
| Nakagami m=0.5 | 82.2 | 55.6 | 48.1 | 37.0 |
| Nakagami m=1 | 80.7 | 54.8 | 48.1 | 36.3 |
| Nakagami m=3 | 83.0 | 55.6 | 50.4 | 35.6 |

Main findings: the SNR matters far more than the noise distribution (all five curves nearly coincide), and autocorrelation pitch detection is much more robust than the cepstrum method.

![Accuracy against SNR](results/day8_accuracy_vs_snr.png)

## How it works

```
audio clip -> mono, 16 kHz, 3 s, peak-normalised
           -> Butterworth band-pass 80 Hz - 7.5 kHz (zero-phase, filtfilt)
           -> 25 ms frames, 50% overlap, Hamming window
           -> features (35 per clip):
                ZCR, RMS, log-energy         mean and std      (6)
                autocorrelation pitch        mean, std, voiced fraction (3)
                13 MFCC                      mean and std      (26)
           -> standardise (training-set statistics)
           -> neural network (patternnet, hidden layers 64 and 32, softmax)
           -> speech | music | noise
```

Implemented from scratch (and checked against MATLAB where a built-in exists): the band-pass design wrapper, framing, ZCR, RMS, energy, autocorrelation and cepstrum pitch, the mel filterbank and MFCC, and the noise generators (Gaussian, Rayleigh, Nakagami-m) with exact SNR scaling.

## Requirements

- MATLAB R2021b or newer (developed on R2026b)
- Signal Processing Toolbox
- Audio Toolbox (used for the built-in `pitch` comparison)
- Deep Learning Toolbox (`patternnet`)
- Statistics and Machine Learning Toolbox (`cvpartition`, stratified splits)
- A microphone, only for the live demo

## Datasets (not included)

The raw audio is too large for this repository. Download these and place them under `data/`:

| Class | Dataset | What to download | Put it in |
| --- | --- | --- | --- |
| Speech | [LibriSpeech](https://www.openslr.org/12) | `dev-clean.tar.gz` (337 MB), then extract | `data/LibriSpeech/` |
| Music | GTZAN (Kaggle: "GTZAN Dataset - Music Genre Classification") | the `Data` folder, which holds `genres_original` | `data/gtzan/Data/` |
| Noise | UrbanSound8K (Kaggle: `chrisfilo/urbansound8k`) | `fold1` to `fold10` and `UrbanSound8K.csv` | `data/UrbanSound8k/` |

Expected layout:

```
data/
  LibriSpeech/LibriSpeech/dev-clean/<speaker>/<chapter>/*.flac
  gtzan/Data/genres_original/<genre>/*.wav
  UrbanSound8k/fold1 ... fold10/*.wav
  UrbanSound8k/UrbanSound8K.csv
```

Please check each dataset's page for its licence and citation terms.

The code builds a balanced set of **300 clips per class** (3 s each, 900 in total) into `data/processed/`.
Noise clips are taken from `air_conditioner`, `drilling`, `engine_idling`, `jackhammer`, `siren`, `car_horn` and `dog_bark`. The classes `street_music` and `children_playing` are left out because they contain music and voices. One corrupted GTZAN file (`jazz.00054.wav`) is skipped.

## Running the project

1. Clone the repository and place the datasets as shown above.
2. Open `src/main.m` and set `projectRoot` to the folder where you cloned the repository.
3. In MATLAB run:

```matlab
run('path\to\audio-classification-matlab\src\main.m')
```

This runs every stage in order and takes roughly 15 to 30 minutes (feature extraction and the noise experiments take the longest). Each stage has an on/off flag at the top of `main.m`, so you can skip stages that are already done.

You can also run the stages one at a time. From the project folder, with `addpath('src')`:

| Script or function | What it does | Main outputs |
| --- | --- | --- |
| `buildDataset` | 300 random 3 s clips per class | `data/processed/` |
| `day3_filter` | Band-pass design and before/after plots | `results/day3_*.png` |
| `day4_features` | ZCR, RMS and energy plots and class averages | `results/day4_*` |
| `day5_pitch` | Autocorrelation and cepstrum pitch, compared with MATLAB `pitch` | `results/day5_*` |
| `day6_mfcc` | Mel filterbank, MFCC, 900 x 35 feature matrix | `features.mat`, `results/day6_*` |
| `day7_classifier` | Trains and evaluates the neural network (3 seeds) | `model.mat`, `results/day7_*` |
| `day8_noise` | Noise robustness and pitch under noise | `results/day8_*` |

## Try it on your own sounds

After `model.mat` exists (run `day7_classifier` or `main.m`), with the project folder as the current folder:

```matlab
addpath('src')
recordAndClassify          % record 3 seconds from the microphone and classify
recordAndClassify(5)       % record 5 seconds
classifyFile('my_sound.wav')   % classify an existing audio file
```

Clips longer than 3 s are split into 3 s segments and the probabilities are averaged. Real microphone recordings differ from the training data, so some mistakes are expected, mainly between music and steady tonal noises.

## Repository structure

```
audio-classification-matlab/
  src/
    main.m                  run the whole pipeline
    buildDataset.m          build the 900-clip dataset
    loadClip.m              read, resample, trim or pad, normalise
    designBandpass.m        Butterworth band-pass (second-order sections)
    frameSignal.m           split a signal into overlapping frames
    timeFeatures.m          ZCR, RMS, energy per frame
    autocorrPitch.m         pitch by autocorrelation
    cepstrumPitch.m         pitch by cepstrum
    pitchTrack.m            frame-by-frame pitch
    melFilterbank.m         triangular mel filters
    myMFCC.m                MFCC step by step
    extractFeatures.m       35-value feature vector for one clip
    makeNoise.m, addNoise.m Gaussian, Rayleigh, Nakagami-m noise at a given SNR
    classifySignal.m        classify any signal with the trained model
    classifyFile.m          classify an audio file
    recordAndClassify.m     record from the microphone and classify
    day3_filter.m ... day8_noise.m   experiment scripts
    checkDataset.m, testLoadClip.m   small checks
  results/                  figures and tables produced by the scripts
  data/                     datasets go here (not tracked)
  features.mat, model.mat   features and trained network
  README.md
```

## Limitations

- The three classes come from three different datasets, so the classifier may partly learn recording differences.
- The dataset is small (900 clips, 135 test clips), so results carry a margin of a few percent.
- The classifier is trained on clean audio only. It is not robust to noise, and accuracy approaches chance level at 0 dB.
- Clips are a fixed 3 s long.
- The cepstrum voicing threshold is fixed and untuned, so the pitch comparison applies to this implementation.

## Ideas for future work

- Train with noise-augmented data to improve robustness.
- Tune the cepstrum voicing threshold.
- Add features that separate tonal noise from music (spectral flatness, spectral centroid).
- Use more speakers and clips, and compare with a CNN on spectrograms.

## References

1. A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, Pearson.
2. L. R. Rabiner and R. W. Schafer, *Digital Processing of Speech Signals*, Prentice Hall, 1978.
3. S. Davis and P. Mermelstein, "Comparison of parametric representations for monosyllabic word recognition in continuously spoken sentences," *IEEE Trans. ASSP*, 1980.
4. J. Salamon, C. Jacoby and J. P. Bello, "A dataset and taxonomy for urban sound research," *ACM Multimedia*, 2014.
5. A. M. Noll, "Cepstrum pitch determination," *J. Acoust. Soc. Am.*, 1967.
6. M. Nakagami, "The m-distribution: a general formula of intensity distribution of rapid fading," 1960.
7. V. Panayotov, G. Chen, D. Povey and S. Khudanpur, "LibriSpeech: an ASR corpus based on public domain audio books," *ICASSP*, 2015.
8. G. Tzanetakis and P. Cook, "Musical genre classification of audio signals," *IEEE Trans. Speech and Audio Processing*, 2002.

## Author

Muhammad Jabir Ikram, BS Computer Engineering, NUST CEME.
