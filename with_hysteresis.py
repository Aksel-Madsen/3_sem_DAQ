from time import sleep
from typing import cast
# Importer biblioteker til at styre strømforsyning og Keithley sourcemeter
from eaps2000 import eaps2k
import csv
import os
import numpy
import pyvisa

# Spørg efter et filnavn, så programmet ved hvor filen skal gemmes i data mappen.
script_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data/hyst_sweep/")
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

# Sweep 0 -> max -> 0; polaritetens fortegn lægges på i selve sweepet
I_up = numpy.linspace(0, I_1, N + 1)
I_space = [float(x) for x in I_up]

# Variabel til tid til induktiv indsvingning i spolen
induction_time = 0.8
after_read_time = 0.2

# Initialiser en konfiguration til strømforsyningen
cfg = eaps2k.get_config_template()
cfg['ACK'] = True
cfg['OVP'] = 40.0
cfg['OCP'] = 10.0
cfg['Vset'] = 42.0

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
mm_current = connect("USB0::0x2A8D::0x0301::MY54507876::INSTR")

def set_current(ps: eaps2k, target: float):
    _ = ps.set_current(target)

# Brug i stedet strømforsyningens egen aflæsning (ps.get_actual()['I']),
# aldrig det vi satte den til, og aldrig multimeterets aflæsning.
def read_current() -> float:
     # Fast 10 A range, ellers autoranger multimeteret og skifter enhed omkring 0
     return float(mm_current.query("MEAS:CURR:DC? 10"))

#def read_current(ps: eaps2k) -> float:
#    return ps.get_actual()['I']

def sweep(ps: eaps2k, points: list[float], writer, file, sign: float):
    for i in points:
        print(sign * i)
        set_current(ps, abs(i))
        sleep(induction_time)
        I_actual = sign * read_current()
        H_y = I_actual * H_constant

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

        writer.writerow([I_actual, H_y, sig1, sig2, sig3])
        file.flush()

with eaps2k('/dev/ttyACM0') as ps:
    cfg['Iset'] = 0.0
    ps.configure(cfg)
    # Tænd for strømforsyningen
    _ = ps.set_output_state(True)

    # Sweep 1: 0 -> +max -> 0
    _ = input("Swap to forward polarity and press enter:")
    sweep(ps, I_space, writer_forward, file_forward, 1.0)

    set_current(ps, 0)
    _ = input("Swap to reverse polarity")

    # Sweep 1: 0 -> -max -> 0
    # 0-punktet måles også her, så reverse-sweepet får sit eget offset-referencepunkt
    sweep(ps, I_space, writer_reverse, file_reverse, -1.0)

