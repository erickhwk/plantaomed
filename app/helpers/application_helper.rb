module ApplicationHelper
  # Returns a contrasting text color (black or white) for a given hex background
  def contrast_color(hex_color)
    return "#111827" if hex_color.blank?
    hex = hex_color.gsub("#", "")
    return "#111827" unless hex.length == 6
    r = hex[0, 2].to_i(16)
    g = hex[2, 2].to_i(16)
    b = hex[4, 2].to_i(16)
    luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255
    luminance > 0.5 ? "#111827" : "#f9fafb"
  end
end
