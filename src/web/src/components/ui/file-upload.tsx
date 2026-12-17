import { Input } from "./input";
export function FileUpload({
  label,
  disabled,
  onPick,
}: {
  label: string;
  disabled?: boolean;
  onPick: (file: File) => void;
}) {
  return (
    <label className="block space-y-2">
      <span>{label}</span>
      <Input
        type="file"
        accept=".pdf,.jpg,.jpeg,.png"
        disabled={disabled}
        onChange={(event) => {
          const file = event.currentTarget.files?.[0];
          if (file) onPick(file);
          event.currentTarget.value = "";
        }}
      />
    </label>
  );
}
