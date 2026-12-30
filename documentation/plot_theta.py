import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

walker = pd.read_csv("extracted_data/Fig6_theta_profiles_digitized.csv")
ours = "t-junction/postProcessing/walkerLines/271/"
ours2 = "t-junction-snappy/postProcessing/walkerLines/252/"
ours3 = "t-junction-snappy/postProcessing/walkerLines/585/"

fig, axes = plt.subplots(1, 3, figsize=(12, 5), sharey=True)
for ax, (xd, name) in zip(axes, [(1.0, "xD1"), (3.0, "xD3"), (5.3, "xD5.3")]):
    w = walker[walker["x_over_D"] == xd]
    ax.plot(w["theta_exp"], w["y_mm"], "ko", label="Experiment")
    ax.plot(w["theta_kEps_case4"], w["y_mm"], "b--", label="Walker k-ε")

    y, theta = np.loadtxt(ours + name + ".xy", usecols=(0, 1), unpack=True)
    ax.plot(theta, -y * 1000, "r-", label="OpenFOAM k-ε")
    
    y_snappy, theta_snappy = np.loadtxt(ours2 + name + ".xy", usecols=(0, 1), unpack=True)
    ax.plot(theta_snappy, -y_snappy * 1000, "g-", label="OpenFOAM k-ε, snappy")

    y_Gausslimlin, theta_Gausslimlin = np.loadtxt(ours3 + name + ".xy", usecols=(0, 1), unpack=True)
    ax.plot(theta_Gausslimlin, -y_Gausslimlin * 1000, "y-", label="OpenFOAM k-ε, Gauss limitedLinear")
    

    ax.set_title(f"x/D = {xd}")
    ax.set_xlabel("theta")
axes[0].set_ylabel("y (mm)")
axes[0].legend()
plt.show()