from time import sleep
from typing import cast

# Importer biblioteker til at styre strømforsyning og Keithley sourcemeter
from eaps2000 import eaps2k
import csv
import os
import numpy
import pyvisa

# Spørg efter et filnavn, så programmet ved hvor filen skal gemmes i data mappen.
script_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data/final_data")
print(script_dir)
while True:
    name = input("Folder name: ")
    folder = os.path.join(script_dir, name)
    path_forward = os.path.join(folder, "forward.csv")
    path_reverse = os.path.join(folder, "reverse.csv")
    if not os.path.exists(folder):
        os.makedirs(folder)
        break
    answer = input(f"{name} already exists. Append to the end of it? (y/n) ")
    if answer.lower() == "y":
        break

# Åben filerne, så python kan tilgå dem
file_forward = open(path_forward, "a", newline="")
writer_forward = csv.writer(file_forward)
file_reverse = open(path_reverse, "a", newline="")
writer_reverse = csv.writer(file_reverse)

# Spørg hvad den mindste og største strøm til spolen skal være
I_1 = float(input("Plus / minus Current limit: "))
# Spørg hvor mange datapunkter man ønsker
N = int(input("Number of points: "))
# Linearity constant between coil current and magnetic field
H_constant = 720.23
# Jordens felt, målt langs spolens akse [A/m]
h_offset = 0.0
# Den strøm der modsvarer jordens felt, bruges som "0" i sweepet
#i_offset = h_offset / H_constant
i_offset = 0.1

# I_1 er +/- om i_offset, så sweepet går fra i_offset-I_1 til i_offset+I_1
# De tre stykker: i_offset-I_1 til i_offset, i_offset til i_offset+I_1 og tilbage, og i_offset til i_offset-I_1
seg1 = [float(x) for x in numpy.linspace(i_offset - I_1, i_offset, N)]
seg2 = numpy.linspace(i_offset, i_offset + I_1, N)
seg2 = [float(x) for x in numpy.concatenate((seg2, seg2[-2::-1]))]  # pyright: ignore[reportAny]
seg3 = [float(x) for x in numpy.linspace(i_offset, i_offset - I_1, N)]

# Variabel til tid til induktiv indsvingning i spolen
induction_time = 0.8
after_read_time = 0.2

# Initialiser en konfiguration til strømforsyningen
cfg = eaps2k.get_config_template()
cfg['ACK'] = True
cfg['OVP'] = 40.0
cfg['OCP'] = 10.0
cfg['Vset'] = 20.0

# Lille hjælpefunktion til at åbne forbindelse til et instrument
def connect(address: str) -> pyvisa.resources.MessageBasedResource:
    rm = pyvisa.ResourceManager()
    return cast(pyvisa.resources.MessageBasedResource, rm.open_resource(address))

# Opsæt de tre Keysight 34465A multimetre, en per chip (forbundet via USB)
# Find de rigtige adresser ved at køre:
#   python3 -c "import pyvisa; print(pyvisa.ResourceManager().list_resources())"
# og ret serienumrene (MY...) herunder så de passer til dine instrumenter
mm1 = connect("USB0::0x2A8D::0x0101::MY54508089::INSTR")
mm2 = connect("USB0::0x2A8D::0x0101::MY54508145::INSTR")
mm3 = connect("USB0::0x2A8D::0x0101::MY54505505::INSTR")

def set_current(ps: eaps2k, target: float):
    _ = ps.set_current(target)

with eaps2k('/dev/ttyACM0') as ps:
    cfg['Iset'] = 0.0
    ps.configure(cfg)
    # Tænd for strømforsyningen
    _ = ps.set_output_state(True)

    # Ramp strømmen ned til -I_1 i 10 skridt, før selve sweepet starter
    _ = input("Swap to reverse polarity and press enter:")
    current_polarity = "reverse"
    for i in numpy.linspace(0, -I_1, 10):
        print(i)
        set_current(ps, abs(float(i)))
        sleep(induction_time)

    # Hele sweepet i én liste: (strøm, hvilken fil, hvilken polaritet segmentet
    # normalt hører til). Med en offset kan enderne af seg1/seg3 selv række
    # over i den anden polaritet, så det tjekkes per punkt herunder.
    points = [(i, "forward", "reverse") for i in seg1]
    for n, i in enumerate(seg2):
        points.append((i, "forward" if n < N else "reverse", "forward"))
    points += [(i, "reverse", "reverse") for i in seg3]

    for i, dest, baseline in points:
        # Hvis strømmen reelt har modsat fortegn af segmentets polaritet
        # (sker når i_offset flytter 0-punktet), så er det den der gælder.
        polarity = baseline
        if baseline == "reverse" and i > 0:
            polarity = "forward"
        elif baseline == "forward" and i < 0:
            polarity = "reverse"

        if polarity != current_polarity:
            current_polarity = polarity
            _ = input(f"Swap to {current_polarity} polarity and press enter:")

        print(i)
        set_current(ps, abs(i))
        sleep(induction_time)
        # PS'en viser kun den positive størrelse, fortegnet kommer fra
        # hvilken polaritet vi rent faktisk står i lige nu.
        I_actual = ps.get_actual()['I']
        if current_polarity == "reverse":
            I_actual = -I_actual
        H_y = I_actual*H_constant

        # Læs spænding fra de tre multimetre, en per chip
        sig1 = float(mm1.query("MEAS:VOLT:DC? 0.2"))
        sig2 = float(mm2.query("MEAS:VOLT:DC? 0.2"))
        sig3 = float(mm3.query("MEAS:VOLT:DC? 0.2"))

        print("Coil current (A):\t", I_actual)
        print("H_y [A/m]:\t\t", H_y)
        print("Signal 1 [V]:\t\t", sig1)
        print("Signal 2 [V]:\t\t", sig2)
        print("Signal 3 [V]:\t\t", sig3)

        sleep(after_read_time)

        if dest == "forward":
            writer_forward.writerow([I_actual, H_y, sig1, sig2, sig3])
            file_forward.flush()
        else:
            writer_reverse.writerow([I_actual, H_y, sig1, sig2, sig3])
            file_reverse.flush()

    # Don't burn down the lab
    print("Setting PS to 0 [A]")
    _ = set_current(ps, 0.0)
