function mg_savefig(name)
%MG_SAVEFIG  Save the current figure as figures/<name>.png in the current folder,
%   always with a white background. Creates the folder if needed.
fig = gcf;
try
    theme(fig, 'light');            % R2025a+ figures
catch
end
set(fig, 'Color', 'w');
d = fullfile(pwd, 'figures');
if exist(d, 'dir') ~= 7, mkdir(d); end
f = fullfile(d, [name '.png']);
if exist('exportgraphics', 'file')
    exportgraphics(fig, f, 'Resolution', 200, 'BackgroundColor', 'white');
else
    saveas(fig, f);
end
end
