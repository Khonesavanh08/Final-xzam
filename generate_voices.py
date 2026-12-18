import asyncio
import os
import edge_tts

# ເລືອກສຽງພາສາລາວ (ເລືອກໃຊ້ 1 ອັນ):
# ສຽງຜູ້ຍິງ: "lo-LA-KeomanyNeural"
# ສຽງຜູ້ຊາຍ: "lo-LA-ChanthavongNeural"
VOICE = "lo-LA-ChanthavongNeural"

# ໂຟນເດີປາຍທາງໃນໂປຣເຈັກ Flutter
OUTPUT_DIR = "assets/audio/voices"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# ລາຍການຄໍາຖາມ (ຊື່ໄຟລ໌ : ຂໍ້ຄວາມທີ່ຈະໃຫ້ AI ອ່ານ)
# ໝາຍເຫດ: ຖ້າໃນ game_data.dart ໃຊ້ຊື່ truth_01 ໃຫ້ປ່ຽນ "truth_1" ເປັນ "truth_01" ໄດ້ເລີຍ
truthS = {
    "luck_06": "ໂຊກດີ! ມອບສິດຂ້າມໂທດໃບໜຶ່ງໃຫ້ຕົນເອງໄວ້ໃຊ້",
}

async def generate_all():
    for card_id, text in truthS.items():
        output_path = os.path.join(OUTPUT_DIR, f"{card_id}.mp3")

        # ຂ້າມໄຟລ໌ທີ່ສ້າງແລ້ວ
        if os.path.exists(output_path) and os.path.getsize(output_path) > 0:
            print(f"ມີແລ້ວ (ຂ້າມ): {output_path}")
            continue

        for attempt in range(3):
            try:
                print(f"ກໍາລັງສ້າງ ({attempt + 1}/3): {output_path} ...")
                communicate = edge_tts.Communicate(text, VOICE)
                await communicate.save(output_path)
                break
            except Exception as e:
                print(f"ບໍ່ສໍາເລັດ: {e}")
                await asyncio.sleep(3)

        # ພັກ 2 ວິນາທີກ່ອນສ້າງໄຟລ໌ຕໍ່ໄປ
        await asyncio.sleep(2)

    print("ແລ້ວ!")

if __name__ == "__main__":
    asyncio.run(generate_all())