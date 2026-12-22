-- Custom general configurations

-- Configure dynamic-cursors (Mouse Shake / Shake to Find)
if hl.plugin.dynamic_cursors then
    hl.config({
        plugin = {
            dynamic_cursors = {
                enabled = true,
                mode = "none",
    
                shake = {
                    enabled = false,
                    threshold = 5.0,  -- Độ nhạy lắc chuột
                    base = 1.5,       -- Phóng to 1.5x (48 -> 72)
                    speed = 4.0,
                    influence = 0.0,
                    limit = 1.5,      -- Giới hạn tối đa 1.5x (size 72)
                    timeout = 800,    -- Thu nhỏ lại sau 0.8s
                    effects = false,
                    ipc = false,
                },
    
                hyprcursor = {
                    nearest = 0,      -- Dùng 0 mượt mà vì theme đã có vector SVG độ phân giải cao
                    enabled = true,
                    resolution = -1,  -- Tự động render độ phân giải cực nét
                    fallback = "left_ptr",
                },
            }
        }
    })
end

-- Auto-disable mirror rule when an external monitor is unplugged
hl.on("monitor.removed", function(monitor)
    local name = (type(monitor) == "table" and monitor.name) or (type(monitor) == "string" and monitor) or nil
    if name and name ~= "eDP-1" then
        hl.monitor({
            output = name,
            mode = "preferred",
            position = "auto",
            scale = 1,
            mirror = "",
        })
    end
end)
