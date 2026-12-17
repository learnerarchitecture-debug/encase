textframer : dialog {
  label = "Encase - Text Frames";
  : row {
    : column {
      : boxed_column {
        label = "Preset";
        : popup_list {
          key = "preset";
          width = 28;
        }
        : row {
          : button {
            key = "presetsave";
            label = "Save preset...";
          }
          : button {
            key = "default";
            label = "Drawing default";
          }
        }
      }
      : boxed_column {
        label = "Frame shape";
        : list_box {
          key = "shape";
          height = 6;
          width = 28;
        }
      }
      : boxed_column {
        label = "Sizing";
        : edit_box {
          key = "padding";
          label = "Padding:";
          edit_width = 8;
        }
        : toggle {
          key = "padmode";
          label = "Absolute (drawing units)";
        }
        : row {
          : edit_box {
            key = "padl";
            label = "L";
            edit_width = 6;
          }
          : edit_box {
            key = "padr";
            label = "R";
            edit_width = 6;
          }
        }
        : row {
          : edit_box {
            key = "padt";
            label = "T";
            edit_width = 6;
          }
          : edit_box {
            key = "padb";
            label = "B";
            edit_width = 6;
          }
        }
        : edit_box {
          key = "amount";
          label = "Corner/bump (%):";
          edit_width = 8;
        }
        : toggle {
          key = "matchrot";
          label = "Match text rotation";
        }
      }
    }
    : column {
      : boxed_column {
        label = "Preview";
        : image {
          key = "preview";
          width = 56;
          height = 15;
          color = 0;
        }
        : text {
          key = "sample";
          label = "Selected text";
        }
      }
      : boxed_column {
        label = "Appearance";
        : popup_list {
          key = "color";
          label = "Color:";
          width = 22;
        }
        : popup_list {
          key = "lw";
          label = "Line weight:";
          width = 22;
        }
        : edit_box {
          key = "lt";
          label = "Linetype:";
          edit_width = 20;
        }
        : edit_box {
          key = "lts";
          label = "LT scale:";
          edit_width = 8;
        }
        : edit_box {
          key = "tc";
          label = "True color (-1 off):";
          edit_width = 10;
        }
        : edit_box {
          key = "trans";
          label = "Transparency (-1 off):";
          edit_width = 8;
        }
      }
    }
  }
  : row {
    : boxed_column {
      label = "Double frame and shadow";
      : edit_box {
        key = "double";
        label = "Outer gap:";
        edit_width = 8;
      }
      : row {
        : edit_box {
          key = "shadowx";
          label = "Shadow X:";
          edit_width = 8;
        }
        : edit_box {
          key = "shadowy";
          label = "Shadow Y:";
          edit_width = 8;
        }
      }
      : popup_list {
        key = "bg";
        label = "Background:";
        width = 20;
      }
      : popup_list {
        key = "bgc";
        label = "Fill color:";
        width = 20;
      }
      : edit_box {
        key = "bgpat";
        label = "Pattern name:";
        edit_width = 10;
      }
      : edit_box {
        key = "bgscale";
        label = "Pattern scale:";
        edit_width = 8;
      }
      : edit_box {
        key = "bgangle";
        label = "Pattern angle:";
        edit_width = 8;
      }
      : edit_box {
        key = "gradname";
        label = "Gradient name:";
        edit_width = 10;
      }
    }
    : boxed_column {
      label = "Layer and behaviour";
      : toggle {
        key = "uselayer";
        label = "Use text layer";
      }
      : edit_box {
        key = "layer";
        label = "Frame layer:";
        edit_width = 20;
      }
      : toggle {
        key = "lock";
        label = "Frames on locked layer";
      }
      : toggle {
        key = "autoframe";
        label = "Auto-frame new text";
      }
      : toggle {
        key = "annorefresh";
        label = "Refresh on annotation scale";
      }
      : toggle {
        key = "extended";
        label = "Tables, leaders, blocks";
      }
    }
  }
  : text {
    key = "status";
    label = "Ready.";
  }
  : row {
    : button {
      key = "help";
      label = "Help";
    }
    : button {
      key = "manager";
      label = "Frame manager...";
    }
    ok_cancel;
  }
}
textframemgr : dialog {
  label = "Encase - Frame Manager";
  : list_box {
    key = "frames";
    height = 18;
    width = 70;
  }
  : row {
    : button {
      key = "select";
      label = "Select";
    }
    : button {
      key = "edit";
      label = "Edit style...";
    }
    : button {
      key = "refresh";
      label = "Refresh";
    }
    : button {
      key = "remove";
      label = "Remove";
    }
    : button {
      key = "scope";
      label = "This space / All layouts";
    }
  }
  : text {
    key = "mstatus";
    label = "Ready.";
  }
  : row {
    : button {
      key = "close";
      label = "Close";
      is_default = true;
    }
  }
}
