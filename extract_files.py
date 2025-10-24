# extract_files.py

import os

# List of all file paths to be included in the output.
# These are the files you provided.
file_paths = [
    r"lib\presentation\views\screens\login_view.dart",
    r"lib\presentation\views\screens\batch_detail_view.dart",
    r"lib\presentation\views\screens\batch_history_view.dart",
    r"lib\presentation\views\screens\home_view.dart",
    r"lib\presentation\views\screens\confirm_apply_view.dart",
    r"lib\presentation\views\screens\new_batch.dart",
    r"lib\presentation\views\screens\master_recipe_view.dart",
    r"linux\CMakeLists.txt",
    r"windows\CMakeLists.txt",
    r"build\.cxx\debug\3w1w4d34\arm64-v8a\CMakeCache.txt",
    r"build\.cxx\debug\3w1w4d34\x86_64\CMakeCache.txt",
    r"build\.cxx\debug\3w1w4d34\armeabi-v7a\CMakeCache.txt",
    r"build\.cxx\debug\3w1w4d34\armeabi-v7a\.cmake\api\v1\reply\cache-v2-c90c8b5f0974742910e6.json",
    r"build\.cxx\debug\3w1w4d34\arm64-v8a\.cmake\api\v1\reply\cache-v2-543fe7db22c9b5e9fe24.json",
    r"build\.cxx\debug\3w1w4d34\x86_64\.cmake\api\v1\reply\cache-v2-ef9859633c287bf3d5e7.json",
    r"windows\flutter\CMakeLists.txt",
    r"pubspec.yaml",
    r"lib\presentation\common\loading_widget.dart",
    r"lib\main.dart",
    r"lib\presentation\views\screens\settings_view.dart",
]

# The name of the file that will contain all the code.
output_filename = "project_dump.txt"

def extract_project_files():
    """
    Reads the content of each file in file_paths and writes it to output_filename.
    """
    # Get the directory where the script is located to build absolute paths.
    script_dir = os.path.dirname(os.path.realpath(__file__))
    
    try:
        with open(os.path.join(script_dir, output_filename), 'w', encoding='utf-8', errors='ignore') as outfile:
            print(f"Writing to {output_filename}...")
            
            for relative_path in file_paths:
                # Create a platform-independent path
                full_path = os.path.join(script_dir, relative_path)
                
                # Use a consistent separator for file paths in the output
                header_path = relative_path.replace('\\', '/')
                
                print(f"  - Processing: {header_path}")
                
                # Write a header for each file
                outfile.write(f"--- START OF FILE: {header_path} ---\n\n")
                
                try:
                    with open(full_path, 'r', encoding='utf-8', errors='ignore') as infile:
                        content = infile.read()
                        outfile.write(content)
                except FileNotFoundError:
                    outfile.write(f"!!! ERROR: File not found at this path !!!\n")
                    print(f"    [Warning] File not found: {full_path}")
                except Exception as e:
                    outfile.write(f"!!! ERROR: Could not read file. Reason: {e} !!!\n")
                    print(f"    [Error] Could not read file: {full_path}. Reason: {e}")

                # Write a footer for each file
                outfile.write(f"\n\n--- END OF FILE: {header_path} ---\n\n")
                
        print(f"\nSuccessfully extracted {len(file_paths)} files into {output_filename}")

    except Exception as e:
        print(f"\nAn error occurred: {e}")

if __name__ == "__main__":
    extract_project_files()
