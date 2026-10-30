{ ... }: {
  flake.nixosModules.carmineConfiguration = { config, pkgs, ... }: {

    imports = [
      ./_hardware-configuration.nix
    ];

    # ── Hostname ──────────────────────────────────────────────────────────
    networking.hostName = "carmine";

    # Headless media server: no display manager or desktop environment.
    # Managed over SSH / Tailscale; services are reached via their web UIs.

    # ── Hardware ──────────────────────────────────────────────────────────
    # Kept for GPU video decode/encode (e.g. Jellyfin transcoding).
    hardware.graphics.enable = true;

    # ── Media Services ────────────────────────────────────────────────────
    users.groups.mediapc = { };

    users.users.mediapc = {
      isSystemUser = true;
      description = "Media PC Services";
      group = "mediapc";
      # Access to /dev/dri for Jellyfin hardware transcoding.
      extraGroups = [ "video" "render" ];
    };

    services.tailscale = {
      enable = true;
      useRoutingFeatures = "server";
    };
  
    services.audiobookshelf = {
      enable = true;
      host = "0.0.0.0";
      port = 8000;
      user = "mediapc";
      group = "mediapc";
      dataDir = "audiobookshelf";
      openFirewall = true;
    };

    age.secrets.sabnzbd = {
      file = ../../../secrets/sabnzbd.age;
      owner = "mediapc";
      group = "mediapc";
    };

    services.sabnzbd = {
      enable = true;
      user = "mediapc";
      group = "mediapc";
      openFirewall = true;
      allowConfigWrite = true;
      # Required for `settings`/`secretFiles` to take effect: with stateVersion
      # < 26.05 this defaults to the legacy ini path, which makes the module
      # ignore all declarative settings. With allowConfigWrite, the existing
      # ini is still merged in first (then settings, then secrets).
      configFile = null;
      secretFiles = [ config.age.secrets.sabnzbd.path ];
      settings = {
        misc = {
          host = "0.0.0.0";
          language = "en";
          helpful_warnings = false;
          email_to = ",";
          queue_complete = "";
          queue_complete_pers = 0;
          refresh_rate = 0;
          interface_settings = "";
          queue_limit = 20;
          fixed_ports = 1;
          direct_unpack_tested = 0;
          sorters_converted = 0;
          enable_https_verification = 1;
          https_port = "";
          web_dir = "Glitter";
          web_color = "Auto";
          https_cert = null;
          https_key = null;
          https_chain = "";
          socks5_proxy_url = "";
          permissions = "";
          download_dir = "Downloads/incomplete";
          download_free = "";
          complete_dir = "Downloads/complete";
          complete_free = "";
          fulldisk_autoresume = 0;
          script_dir = "";
          nzb_backup_dir = "";
          admin_dir = "admin";
          backup_dir = "";
          dirscan_dir = "";
          dirscan_speed = 5;
          password_file = "";
          log_dir = "logs";
          max_art_tries = 3;
          top_only = 0;
          sfv_check = 1;
          script_can_fail = 0;
          enable_recursive = 1;
          flat_unpack = 0;
          par_option = "";
          pre_check = 0;
          nice = "";
          win_process_prio = 3;
          ionice = "";
          fail_hopeless_jobs = 1;
          fast_fail = 1;
          auto_disconnect = 1;
          pre_script = "None";
          end_queue_script = "None";
          no_dupes = 0;
          no_series_dupes = 0;
          no_smart_dupes = 0;
          dupes_propercheck = 1;
          pause_on_pwrar = 1;
          ignore_samples = 0;
          deobfuscate_final_filenames = 1;
          auto_sort = "";
          direct_unpack = 0;
          propagation_delay = 0;
          folder_rename = 1;
          replace_spaces = 0;
          replace_underscores = 0;
          replace_dots = 0;
          safe_postproc = 1;
          pause_on_post_processing = 0;
          enable_all_par = 0;
          sanitize_safe = 0;
          cleanup_list = ",";
          unwanted_extensions = ",";
          action_on_unwanted_extensions = 0;
          unwanted_extensions_mode = 0;
          new_nzb_on_failure = 0;
          history_retention = 0;
          history_retention_option = "all";
          history_retention_number = 0;
          quota_size = "";
          quota_day = "";
          quota_resume = 0;
          quota_period = "m";
          enable_tv_sorting = 0;
          tv_sort_string = "";
          tv_categories = "tv,";
          enable_movie_sorting = 0;
          movie_sort_string = "";
          movie_sort_extra = "-cd%1";
          movie_categories = "movies,";
          enable_date_sorting = 0;
          date_sort_string = "";
          date_categories = "tv,";
          schedlines = ",";
          rss_rate = 60;
          ampm = 0;
          start_paused = 0;
          preserve_paused_state = 0;
          enable_par_cleanup = 1;
          process_unpacked_par2 = 1;
          enable_unrar = 1;
          enable_7zip = 1;
          enable_filejoin = 1;
          enable_tsjoin = 1;
          overwrite_files = 0;
          ignore_unrar_dates = 0;
          backup_for_duplicates = 0;
          empty_postproc = 0;
          wait_for_dfolder = 0;
          rss_filenames = 0;
          api_logging = 1;
          disable_archive = 0;
          warn_dupl_jobs = 0;
          keep_awake = 1;
          tray_icon = 1;
          allow_incomplete_nzb = 0;
          enable_broadcast = 1;
          ipv6_hosting = 0;
          ipv6_staging = 0;
          api_warnings = 1;
          no_penalties = 0;
          x_frame_options = 1;
          allow_old_ssl_tls = 0;
          enable_season_sorting = 1;
          verify_xff_header = 0;
          rss_odd_titles = "nzbindex.nl/, nzbindex.com/, nzbclub.com/";
          quick_check_ext_ignore = "nfo, sfv, srr";
          req_completion_rate = "100.2";
          selftest_host = "self-test.sabnzbd.org";
          movie_rename_limit = "100M";
          episode_rename_limit = "20M";
          size_limit = 0;
          direct_unpack_threads = 3;
          history_limit = 10;
          wait_ext_drive = 5;
          max_foldername_length = 246;
          nomedia_marker = "";
          ipv6_servers = 1;
          url_base = "";
          host_whitelist = ",";
          local_ranges = ",";
          max_url_retries = 10;
          downloader_sleep_time = 10;
          receive_threads = 2;
          switchinterval = "0.005";
          ssdp_broadcast_interval = 15;
          ext_rename_ignore = ",";
          unrar_parameters = "";
          outgoing_nntp_ip = "";
          email_account = "";
          email_pwd = "";
          email_dir = "";
          email_cats = "*,";
        };
        servers."news.usenet.farm" = {
          name = "news.usenet.farm";
          displayname = "news.usenet.farm";
          host = "news.usenetfarm.eu";
          port = 563;
          timeout = 60;
          connections = 40;
          ssl = true;
          ssl_verify = 3;
          ssl_ciphers = "";
          enable = true;
          required = true;
          optional = false;
          retention = 0;
          expire_date = "";
          quota = "";
          usage_at_start = 0;
          priority = 0;
          notes = "";
        };
        servers."ssl-us.astraweb.com" = {
          name = "ssl-us.astraweb.com";
          displayname = "ssl-us.astraweb.com";
          host = "ssl-us.astraweb.com";
          port = 563;
          timeout = 60;
          connections = 8;
          ssl = true;
          ssl_verify = 3;
          ssl_ciphers = "";
          enable = true;
          required = false;
          optional = false;
          retention = 0;
          expire_date = "";
          quota = "";
          usage_at_start = 0;
          priority = 99;
          notes = "";
        };
      };
    };

    services.jellyfin = {
      enable = true;
      user = "mediapc";
      group = "mediapc";
      openFirewall = true;

      # Radeon 780M (HawkPoint) via VA-API. Codec lists match `vainfo` output.
      hardwareAcceleration = {
        enable = true;
        type = "vaapi";
        device = "/dev/dri/renderD128";
      };
      transcoding = {
        enableHardwareEncoding = true;
        hardwareDecodingCodecs = {
          h264 = true;
          hevc = true;
          hevc10bit = true;
          vp9 = true;
          av1 = true;
        };
        hardwareEncodingCodecs = {
          hevc = true;
          av1 = true;
        };
      };
      # Without this, the settings above are ignored because encoding.xml
      # already exists. Transcoding changes made in the web UI will be
      # overwritten on service restart (a backup is kept).
      forceEncodingConfig = true;
    };

    services.sonarr = {
      enable = true;
      user = "mediapc";
      group = "mediapc";
      openFirewall = true;
    };

    services.radarr = {
      enable = true;
      user = "mediapc";
      group = "mediapc";
      openFirewall = true;
    };

    # ── System Packages ───────────────────────────────────────────────────
    environment.systemPackages = with pkgs; [
      amdgpu_top
    ];

    # ── State Version ─────────────────────────────────────────────────────
    system.stateVersion = "25.11";
  };
}
