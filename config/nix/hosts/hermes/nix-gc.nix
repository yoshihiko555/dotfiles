{ ... }:
{
  # Nix store の自動 GC。常時稼働の hermes は放置すると世代が溜まり続けるため、
  # 週次で古い世代を削除する。
  nix.gc = {
    automatic = true;
    # nix-darwin の既定値と同じ日曜 3:15。
    interval = [
      {
        Weekday = 7;
        Hour = 3;
        Minute = 15;
      }
    ];
    # rollback 可能な期間を十分に残すための保守的な設定。
    options = "--delete-older-than 30d";
  };
}
