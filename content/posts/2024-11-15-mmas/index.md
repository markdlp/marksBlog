---
title: "Parametric Study of a Microwave Absorber Based on Metamaterials"
date: 2024-11-15T14:03:39Z
slug: "mmas"
draft: true
description: "Designing, modeling, and running the baseline frequency-domain simulation of a four-fold symmetric metamaterial microwave absorber (MMA) unit cell in CST Studio Suite."
summary: "Hands-on walkthrough of building a metamaterial microwave absorber unit cell in CST Studio Suite (2.7–12.7 GHz), from layer stackup and geometry to initial E-field simulations and S-parameter evaluation."
tags: ["electromagnetics", "metamaterials", "cst", "university"]
categories: ["Engineering"]
---
{{< katex >}}

*This post is a work in progress as I continue developing the parametric study.*

In the fall semester of the 2024–2025 academic year, I took on a university project to design and analyze a microwave absorber based on metamaterials. I am documenting the unit-cell development and simulation workflow here to keep the process public—and to sharpen my own understanding by explaining it to this figurative rubber :duck: that *is* my editor. The full university report lives in a dedicated GitHub repository [here](https://github.com/markdlp/ParametricStudy_MicrowaveAbsorberBasedOnMetamaterials).

## Background & Physics

Microwave absorbers suppress unwanted electromagnetic interference (EMI) across applications ranging from radar cross-section reduction and anechoic chambers to everyday electronics. Conventional absorbers work well, but they tend to be bulky and narrowband.

Metamaterial-based microwave absorbers (MMAs) offer a much thinner, lighter, and highly tunable alternative. Building on the theoretical groundwork for engineered electromagnetic media—pioneered by Victor Veselago's work on left-handed materials—MMAs use sub-wavelength periodic geometries to tailor their effective permittivity \\(\varepsilon_r(\omega)\\) and permeability \\(\mu_r(\omega)\\) so that incident waves are dissipated rather than reflected.

At its core, this design uses a stacked unit cell with four distinct regions from top to bottom:

- **Resonance layer:** a periodic copper pattern (\\(d = 0.035\text{ mm}\\)) sitting on top of the substrate
- **Dielectric substrate:** lossy FR-4 (\\(\varepsilon_r = 4.3\\), \\(\tan\delta = 0.025\\), \\(\mu_r = 1\\))
- **Air spacer:** a thick air gap separating the dielectric from the ground plane to help broaden bandwidth
- **Ground plane:** a solid copper backplate (\\(d = 0.035\text{ mm}\\)) that blocks transmission

Maximizing absorption comes down to **impedance matching**. The effective wave impedance of the absorber and its amplitude reflection coefficient at normal incidence are:

$$
Z(\omega) = Z_0 \sqrt{\frac{\mu_r(\omega)}{\varepsilon_r(\omega)}} \qquad \Gamma(\omega) = \frac{Z(\omega) - Z_0}{Z(\omega) + Z_0}
$$

where \\(Z_0 \approx 377 \Omega\\) is the impedance of free space. When the unit cell is tuned so that \\(Z(\omega) \approx Z_0\\), reflection drops toward zero and incident microwave energy enters the structure to dissipate inside the lossy substrate and conductive elements.

## Unit Cell Modeling in CST

### Vertical Stackup

To keep the top metallization clean and easy to extrude later, I placed the FR-4 substrate, the air spacer, and the copper backplate strictly below \\(Z = 0\\). That leaves the \\(Z = 0\\) plane open for the resonance pattern to sit directly on top of the dielectric and grow upward along \\(+Z\\).

Switching CST Studio Suite to an orthographic side view removes perspective distortion and gives a clear sense of scale—the air spacer completely dwarfs both the FR-4 substrate (left, green) and the copper backplate (right, yellow):

![Orthographic side view of the MMA vertical stackup showing the FR-4 substrate, air spacer, and copper backplate](img/vertical-layout.png)

### Resonance Layer: Ring and Four-Fold Arrows

Next comes the top copper resonance pattern, starting with a central ring (inner radius \\(r_1 = 2.0\text{ mm}\\), outer radius \\(r_2 = 2.7\text{ mm}\\), thickness \\(d = 0.035\text{ mm}\\)) centered on the FR-4 face:

![3D view of the copper ring on top of the FR-4 substrate with the air spacer and copper backplate behind it](img/ring.png)

Four diagonal arrows of uniform width \\(\alpha = 0.5\text{ mm}\\) extend outward from the ring toward the unit-cell corners. To keep each arrow shaft strictly parallel along the diagonal \\(y = x\\), its two base vertices \\((x_1, x_2)\\) and \\((x_2, x_1)\\) must lie on the outer ring circle \\(x_1^2 + x_2^2 = r_2^2\\) while remaining separated by \\(\sqrt{2}|x_1 - x_2| = \alpha\\). Solving those two constraints directly gives:

$$
x_{1,2} = \frac{\sqrt{4r_2^2 - \alpha^2} \pm \alpha}{2\sqrt{2}}
$$

Substituting \\(r_2 = 2.7\text{ mm}\\) and \\(\alpha = 0.5\text{ mm}\\) yields the first-quadrant base coordinates \\((2.078, 1.724)\text{ mm}\\) and \\((1.724, 2.078)\text{ mm}\\). Mirroring that single arrow across the \\(X\\), \\(Y\\), and \\(XY\\) planes completes all four quadrants, and extruding the closed curve by \\(d = 0.035\text{ mm}\\) of copper finishes the baseline unit cell:

![Top-down view of the completed copper ring and four symmetric arrows on the FR-4 substrate](img/ring-and-arrows.png)

## Frequency-Domain Simulation

With the baseline geometry in place (before introducing lumped resistors or parametric sweeps), I set up CST's frequency-domain solver across **2.7–12.7 GHz** under normal incidence (\\(\theta = 0^\circ\\), \\(\phi = 0^\circ\\)):

- **XY boundaries:** periodic unit-cell conditions to emulate an infinite array
- **Excitation port (\\(Z_{\max}\\)):** Floquet port positioned in front of the cell, oriented toward the absorber in full-plane coordinates
- **Back boundary (\\(Z_{\min}\\)):** absorbing condition behind the copper ground plane

The adaptive tetrahedral solver converges to a high-frequency mesh of **27,156 tetrahedrons**, concentrating refinement cleanly around the ring edges and the narrow gaps between neighboring arrow tips:

![High-frequency tetrahedral mesh of the periodic metamaterial unit cell](featured.png)

### Electric Field Distribution

Sampling the electric field monitors at **2.7 GHz**, **7.7 GHz**, and **12.7 GHz** for the first Floquet polarization mode \\(Z_{\max}(1)\\) shows intense field confinement across the horizontal gaps between adjacent arrow heads:

| 2.7 GHz | 7.7 GHz | 12.7 GHz |
| :---: | :---: | :---: |
| ![Electric field distribution at 2.7 GHz for Zmax(1)](img/e-field-zmax1-2.7ghz.gif) | ![Electric field distribution at 7.7 GHz for Zmax(1)](img/e-field-zmax1-7.7ghz.gif) | ![Electric field distribution at 12.7 GHz for Zmax(1)](img/e-field-zmax1-12.7ghz.gif) |

Because the ring-and-arrows pattern has four-fold (\\(C_4\\)) rotational symmetry, the orthogonal mode \\(Z_{\max}(2)\\) produces the same field pattern rotated by \\(90^\circ\\) (concentrating across the vertical gaps instead)—a direct visual confirmation of polarization insensitivity at normal incidence.

## Evaluating Absorptivity & What's Next

To turn these field simulations into absorber performance metrics, we extract the scattering parameters from CST: \\(S_{11}(\omega)\\) captures reflection at \\(Z_{\max}\\), while \\(S_{21}(\omega)\\) captures transmission through the structure. Power reflectance is \\(R(\omega) = |S_{11}(\omega)|^2\\) and power transmittance is \\(T(\omega) = |S_{21}(\omega)|^2\\), giving the frequency-dependent absorptivity:

$$
A(\omega) = 1 - R(\omega) - T(\omega) = 1 - |S_{11}(\omega)|^2 - |S_{21}(\omega)|^2
$$

Because the solid \\(0.035\text{ mm}\\) copper backplate is many times thicker than copper's skin depth across 2.7–12.7 GHz, transmission is negligible (\\(|S_{21}(\omega)|^2 \approx 0\\)) and absorptivity reduces cleanly to \\(A(\omega) \approx 1 - |S_{11}(\omega)|^2\\). From the same S-parameters, we can also retrieve the normalized effective impedance \\(z(\omega) = Z(\omega)/Z_0\\) and check how closely \\(\text{Re}(z) \to 1\\) and \\(\text{Im}(z) \to 0\\) track free space across the band.

From here, the next steps in this study are:

- Plot and analyze the baseline \\(S_{11}\\), normalized impedance \\(z(\omega)\\), and absorptivity curves from the unloaded unit cell.
- Place lumped resistors across the high-field inter-cell gaps highlighted in the E-field animations to introduce controlled ohmic loss.
- Run parametric sweeps over resistor values and key geometric dimensions (ring radii, arrow width, and air-spacer thickness) to widen the high-absorption bandwidth.
