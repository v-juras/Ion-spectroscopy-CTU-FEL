# Ion-spectroscopy-CTU-FEL
Code used for processing spectra of proton or other ion emission using CR-39 nuclear track detectors with step-wedge absorbtion filters.

Written in MatLab.

## Description Step-Wedge spectroscopy method
We have used CR-39 solid-state nuclear track detectors for particle detection. After iradiation and etching in NaOH, CR-39 is capable of visualising incident particles. Step-wedge method utilizes absorbtion filters with various discrete thickness to shiled incident particles of various energies, corresponding to the filter thickness. After scanning the CR-39 and counting the particle track density behind each absorption filter, subtrating the track densities of neighbouring filters and dividing by the energy bandwith yields part of the resulting energy spectrum of the energy range. Doing so repeatedly for each energy bandwith calculates the whole spectrum. This code is used for measuring the track densities from scanned pictures and calculating the final spectrum, including statistical uncertainties. Detailed description of CR-39, absorption filters and step-range spectroscopy method is included in Master's thesis Diagnostics of Fusion Protons in Pinch Plasmas (https://dspace.cvut.cz/entities/publication/4044fd46-9073-4f30-b3ae-59fdb9a76033).

Code is compatible with any microscope used for scanning the CR-39 detectors, commonly used with Leica DVM6 digial microscope. Scanned images must contain metadata of real image size.

Consists of 4 functions:
* crEdit - preprocess scanned images
* crFind - run Hough Transform and find circular ion tracks on the images
* crGive - process the final spectrum
* crSpectrum - plot the final spectra, calculate uncertainties and track parameters

All of the fucntions above have also alternatives crEditSubf, crFindSubf, crGiveSubf, crSpectrumSubf which run the codes for all subfolders in current directory.

Detailed Description of the code is in the file "CR software pack documentation EN.pdf"
