# Ion-spectroscopy-CTU-FEL
Process spectra of proton or other ion emission using CR-39 track detector with step-wedge absorbtion filters

Written in MatLab

Compatible with any microscope used for scanning the CR-39 detectors, commonly used with Leica DVM6 digial microscope

Consists of 4 functions:
* crEdit - preprocess scanned images
* crFind - run Hough Transform and find circular ion tracks on the images
* crGive - process the final spectrum
* crSpectrum - plot the final spectra, calculate uncertainties and track parameters

All of the fucntions above have also alternatives crEditSubf, crFindSubf, crGiveSubf, crSpectrumSubf which run the codes for all subfolders in current directory

Detailed Description of the code is in the file "" (Czech language)
