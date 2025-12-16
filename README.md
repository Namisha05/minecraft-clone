# Minecraft Clone

## Overview
This project was developed for my Game Development course as a clone of the popular game **Minecraft**. It explores the core mechanics of 3D game development including player movement, inventory systems, block placement, and dynamic UI updates.

---

## 🎮 New Features & Controls

### Key Bindings

| Key / Action            | Description                              |
|------------------------|------------------------------------------|
| `W`, `A`, `S`, `D`     | Move forward, left, back, and right       |
| `Space`                | Jump                                      |
| `E`                    | Select next available block               |
| `Q`                    | Select previous available block           |
| `Left Click`           | Place selected block                      |
| `Right Click`          | Break block                               |
| `C`                    | Craft selected recipe (if implemented)    |

### How to Use the Features

- **Block Selection:**  
  Use `E` and `Q` to scroll through available blocks in your inventory. The currently selected 
  block is displayed on the UI.

- **Inventory System:**  
  As you break blocks, they are automatically added to your inventory. The inventory counts are 
  shown on the screen and update in real-time.

- **Block Placement and Removal:**  
  Aim at a surface and use `Left Click` to place the selected block. Use `Right Click` to break a 
  block and collect it into your inventory.

- **UI Labels:**  
  The screen displays the number of each block type you own as well as the currently selected one 
  for placement.


## 🧠 Challenges Faced & Solutions

- **Challenge 1: Syncing Block Selection and UI Update**  
  The selected block label wasn’t updating properly when new blocks were added to the inventory.  

  **Solution:**  
  I carefully structured the `update_inventory`, `update_available_blocks`, and `update_selected_label` 
  functions so that each update reflects across all relevant UI components. Debugging step-by-step and 
  using documentation helped me solve the syncing issue.

## 🖼️ Screenshots

| Screenshots                                  |
|----------------------------------------------|
| ![GamePlay](screenshots/ss1.PNG )            |
| ![Inventory](screenshots/ss2.PNG)            |
| ![Break Box](screenshots/break.PNG)          |
| ![Crafting](screenshots/crafted.PNG)         |
| ![Selecting](screenshots/diff_selection.PNG) |
| ![Day/Night](screenshots/ss3.PNG)            |


## 🌙 Optional Extensions Implemented

- **Day/Night Cycle**  
  I implemented a smooth day and night cycle using a directional light and animation logic. 
  This enhances immersion by adding a real-time environmental effect similar to Minecraft’s 
  original world dynamics.
