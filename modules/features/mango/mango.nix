{ self, ... }:
{
  flake.homeModules.mangowc =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      mod = "SUPER";
      noctalia = "${pkgs.unstable.noctalia}/bin/noctalia";
      noctalia-colors = ".config/mango/noctalia.conf";
      ghostty =
        if config.preferences.distro == "ubuntu" then "${pkgs.ghostty}/bin/ghostty" else "ghostty";

      polkit = "/usr/lib/polkit-kde-authentication-agent-1";

      # Generate mango monitor_rule lines from preferences.monitors
      monitors = lib.concatStringsSep "\n        " (
        map (
          m:
          let
            parts =
              lib.optional (m.name != "") "name:${m.name}"
              ++ lib.optional (m.make != "") "make:${m.make}"
              ++ lib.optional (m.model != "") "model:${m.model}"
              ++ lib.optional (m.serial != "") "serial:${m.serial}"
              ++ [
                "width:${toString m.width}"
                "height:${toString m.height}"
                "refresh:${toString m.refresh}"
                "x:${toString m.x}"
                "y:${toString m.y}"
                "scale:${toString m.scale}"
              ];
          in
          "monitor_rule=${lib.concatStringsSep "," parts}"
        ) config.preferences.monitors
      );

      dotfiles = config.preferences.path.dotfiles;

      # Calculate the subdirectory directory from root this module is in
      subDir = self.lib.subDir __curPos;
    in
    {
      preferences.aptPackages = [
        "polkit-kde-agent-1"
        "xdg-desktop-portal-gtk"
        "xdg-desktop-portal-wlr"
        "wlr-randr"
      ];

      preferences.pacmanPackages = [
        "polkit-kde-agent"
        "xdg-desktop-portal"
        "xdg-desktop-portal-gtk"
        "xdg-desktop-portal-wlr"
        "wlr-randr"
      ];

      home.packages = [ pkgs.unstable.mango ];

      home.file.".config/mango/config.conf".text = ''
        exec_once=${noctalia}
        exec_once=${polkit}

        cursor_theme=capitaine-cursors-light
        cursor_size=24

        # ----------------------------
        # Environment variables

        # HACK: 3D accel is broken on mango
        #env=LIBGL_ALWAYS_SOFTWARE,1
        #env=WLR_RENDERER,pixman
        #env=WLR_NO_HARDWARE_CURSORS,1

        # ----------------------------
        # Look and feel

        border_px=3
        gap_inner_horizontal=15
        gap_inner_vertical=15
        overview_gap_inner=30
        gap_outer_horizontal=15
        gap_outer_vertical=15
        overview_gap_outer=40

        source_optional=~/${noctalia-colors}

        # Master-stack layout
        new_is_master=0
        smart_gaps=1
        default_master_factor=0.55
        default_master_count=1
        no_border_when_single=1

        # Overview hot corner
        enable_hotarea=0

        # Drag
        #   https://mangowm.github.io/docs/wm/configuration/miscellaneous#focus--input
        drag_tile_to_tile=1
        drag_corner=4 # auto-detect

        # ----------------------------
        # Monitors

        ${monitors}

        # ----------------------------
        # Input

        xkb_rules_layout=us
        xkb_rules_options=caps:swapescape

        # ----------------------------
        # Keybinds

        #--- General ---#

        # Terminal
        bind=${mod},Return,spawn,${ghostty}
        #bind=${mod},O,spawn,gnome-terminal

        # App launcher
        bind=${mod},D,spawn,${noctalia} msg panel-toggle launcher

        # Lock screen
        bind=${mod},C,spawn,${noctalia} msg session lock

        # Screenshot
        bind=NONE,Print,spawn,${config.preferences.user.home}/.local/bin/screenshot

        #--- Control ---#

        # Hot-reload config
        bind=${mod}+SHIFT,R,reload_config

        # Close mango
        bind=${mod}+SHIFT,M,quit

        #--- Window ---#

        bind=${mod},Q,killclient

        #-- State/flags --#

        # Toggle fullscreen mode
        bind=${mod},F,togglefullscreen

        # Toggle tiled/floating
        bind=${mod},Space,togglefloating

        #-- Focus --#

        # Focus window in direction
        bind=${mod},H,focusdir,left
        bind=${mod},L,focusdir,right
        bind=${mod},K,focusdir,up
        bind=${mod},J,focusdir,down
        bind=${mod},Left,focusdir,left
        bind=${mod},Right,focusdir,right
        bind=${mod},Up,focusdir,up
        bind=${mod},Down,focusdir,down

        # Focus previous/next window
        bind=${mod},Tab,toggleoverview
        bind=${mod}+SHIFT,Tab,toggleoverview

        # Focus tag
        bind=${mod},1,view,1
        bind=${mod},2,view,2
        bind=${mod},3,view,3
        bind=${mod},4,view,4
        bind=${mod},5,view,5
        bind=${mod},6,view,6
        bind=${mod},7,view,7
        bind=${mod},8,view,8
        bind=${mod},9,view,9

        # Focus previous/next tag
        bind=${mod},minus,viewtoleft
        bind=${mod},equal,viewtoright

        # Focus last workspace
        bind=${mod},grave,view,-1

        # Focus previous/next monitor
        bind=${mod},bracketleft,focusmon,left
        bind=${mod},bracketright,focusmon,right

        # Special workspace (scratchpad)
        bind=${mod},T,toggle_scratchpad

        #-- Move --#

        # Move window in direction
        bind=${mod}+SHIFT,H,exchange_client,left
        bind=${mod}+SHIFT,L,exchange_client,right
        bind=${mod}+SHIFT,K,exchange_client,up
        bind=${mod}+SHIFT,J,exchange_client,down
        bind=${mod}+SHIFT,Left,exchange_client,left
        bind=${mod}+SHIFT,Right,exchange_client,right
        bind=${mod}+SHIFT,Up,exchange_client,up
        bind=${mod}+SHIFT,Down,exchange_client,down

        # Send window to tag
        bind=${mod}+SHIFT,1,tagsilent,1
        bind=${mod}+SHIFT,2,tagsilent,2
        bind=${mod}+SHIFT,3,tagsilent,3
        bind=${mod}+SHIFT,4,tagsilent,4
        bind=${mod}+SHIFT,5,tagsilent,5
        bind=${mod}+SHIFT,6,tagsilent,6
        bind=${mod}+SHIFT,7,tagsilent,7
        bind=${mod}+SHIFT,8,tagsilent,8
        bind=${mod}+SHIFT,9,tagsilent,9

        # Move window to previous/next workspace
        bind=${mod}+SHIFT,minus,tagtoleft
        bind=${mod}+SHIFT,equal,tagtoright

        # Move window to previous/next monitor
        bind=${mod}+SHIFT,bracketleft,tagmon,left
        bind=${mod}+SHIFT,bracketright,tagmon,right

        # Move floating window
        bind=CTRL+ALT,H,smartmovewin,left
        bind=CTRL+ALT,L,smartmovewin,right
        bind=CTRL+ALT,K,smartmovewin,up
        bind=CTRL+ALT,J,smartmovewin,down
        bind=CTRL+ALT,Left,smartmovewin,left
        bind=CTRL+ALT,Right,smartmovewin,right
        bind=CTRL+ALT,Up,smartmovewin,up
        bind=CTRL+ALT,Down,smartmovewin,down

        # Swap window with master window
        bind=${mod}+ALT,F,zoom

        # Special workspace (scratchpad)
        bind=${mod}+SHIFT,T,minimized
        bind=${mod}+SHIFT,U,restore_minimized

        #-- Resize --#

        # Resize windows
        bind=${mod}+ALT,H,resizewin,-10,+0
        bind=${mod}+ALT,L,resizewin,+0,+10
        bind=${mod}+ALT,K,resizewin,+0,-10
        bind=${mod}+ALT,J,resizewin,+10,+0
        bind=${mod}+ALT,Left,resizewin,-10,+0
        bind=${mod}+ALT,Right,resizewin,+0,+10
        bind=${mod}+ALT,Up,resizewin,+0,-10
        bind=${mod}+ALT,Down,resizewin,+10,+0

        # Move/resize windows with mainMod + LMB/RMB and dragging
        mousebind=${mod},btn_left,moveresize,curmove
        mousebind=${mod},btn_right,moveresize,curresize

        # ----------------------------
        # Windows and tags

        # Set to floating
        window_rule=is_floating:1,app_id:imv
        window_rule=is_floating:1,app_id:mpv
        window_rule=is_floating:1,app_id:firefox,title:Library
        window_rule=is_floating:1,app_id:firefox,title:^About.*
        window_rule=is_floating:1,app_id:thunar,title:File Operation Progress
        window_rule=is_floating:1,app_id:thunar,title:Rename ".*"

        tag_rule=id:1,layout_name:tile
        tag_rule=id:2,layout_name:right_tile
        tag_rule=id:3,layout_name:tile
        tag_rule=id:4,layout_name:tile
        tag_rule=id:5,layout_name:tile
        tag_rule=id:6,layout_name:tile
        tag_rule=id:7,layout_name:tile
        tag_rule=id:8,layout_name:tile
        tag_rule=id:9,layout_name:tile
      '';

      # noctalia.conf wont be linked from Nix store, so it remains writable
      home.file."${noctalia-colors}".source =
        config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${subDir}/dotfiles/${noctalia-colors}";

      # Make mango discoverable by the display manager
      home.activation.mango =
        let
          mango = ''
            [Desktop Entry]
            Name=Mango
            Comment=Lightweight Wayland compositor based on dwl
            Exec=${pkgs.unstable.mango}/bin/mango
            Type=Application
            DesktopNames=mango
          '';
        in
        lib.hm.dag.entryAfter [ "checkLinkTargets" ] ''
          /bin/sudo mkdir -p /usr/share/wayland-sessions
          printf '%s' '${mango}' | /bin/sudo tee /usr/share/wayland-sessions/mango.desktop > /dev/null
        '';
    };

}
