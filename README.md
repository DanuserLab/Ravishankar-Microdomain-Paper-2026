# Code Repository for Ravishankar et al., 2026 (Cell Systems)

This repository contains the code for the Ravishankar et al. publication _Delineation of signaling microdomains from live cell movies_ (to appear in Cell Systems, 2026)


## Background and Overview

The Rho GTPases are a family of small GTPases that govern various cellular processes, including cell migration, through their sophisticated spatiotemporal patterning as visualized by FRET microscopy.

<img src="microdomain/figsForREADME/MarstonSnapshot.jpg" width="60%">
[1]


This patterning is thought to be driven by the confluence of regulatory elements in a discrete region of the cell for a fixed period of time. We define these regions as microdomains.

<img src="microdomain/figsForREADME/figure1_01.jpg" width="30%">

Microdomains are not simply elevations in signaling activity, and tagging all the relevant regulatory elements that could contribute to a microdomain is impractical. Here we propose a method to identify microdomains by measuring and tracking local time-series coordination over multiple spatial and temporal scales. We convert our signaling intensity movie into a coordination movie from which we can isolate and track microdomains in space and time.

<img src="microdomain/figsForREADME/figure1_02.jpg" width="60%">

For a graphical overview of each step of the method, see Figure 2 in the corresponding paper. 

## Getting Started
Relevant data can be found in the following [Zenodo Repository](https://doi.org/10.5281/zenodo.20043128).
We recommend using MATLAB version 2023a. 

The walkthrough scripts can be used to demo the method. Set the path in MATLAB to the downloaded compiledData folder. 

Then in MATLAB enter

```
WalkthroughSimulation
```
to run the microdomain method.

Sample visualized as tifs with be saved with 
```
VisualizeSimMovie
```

WalkthroughMarston is an additional walkthrough using a Cdc42 cell. 

Important parameters for microdomain detection can be found in the ```KeyParameters.txt``` file.

The ```results``` folder contains the crucial scripts relevant to Figures 3-5. 

## Contact Info
Questions? 

Please contact 
Roshan Ravishankar
roshan.ravishankar@UTSouthwestern.edu

## License

See the LICENSE.txt file for details


## Paper
Ravishankar R., Marston D., Hahn KM., Hodgson L, Danuser G.,
_Delineation of signaling microdomains from live cell movies_.
Cell Systems, 2026

## Citations
[1] Marston, D.J., et al., Multiplexed GTPase and GEF biosensor imaging enables network connectivity analysis. Nature Chemical Biology, 2020. 16(8): p. 826–+