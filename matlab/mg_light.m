function mg_light()
%MG_LIGHT  Make all new figures use a white background (light theme).
%   R2025a+ (dark theme by default): sets the default figure theme to light.
%   Older versions: sets white figure/axes colours. Safe to call on any version.
try
    set(groot, 'DefaultFigureTheme', 'light');
catch
end
set(groot, 'DefaultFigureColor', 'w');
set(groot, 'DefaultAxesColor', 'w');
set(groot, 'DefaultAxesXColor', [0.15 0.15 0.15]);
set(groot, 'DefaultAxesYColor', [0.15 0.15 0.15]);
set(groot, 'DefaultTextColor', [0.15 0.15 0.15]);
end
