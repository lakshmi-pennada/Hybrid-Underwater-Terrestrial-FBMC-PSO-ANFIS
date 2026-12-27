function [y, h_eff] = underwater_channel(x, snr_db, cfg)
    if nargin < 3 || isempty(cfg)
        cfg = struct('freq_khz', 15, 'dist_km', 2.0, 'fd_hz', 15, 'fs', 48000);
    end
    f = cfg.freq_khz;
    d = cfg.dist_km;
    alpha_db_km = 0.11 * f^2 / (1 + f^2) + ...
                  44 * f^2 / (4100 + f^2) + ...
                  2.75e-4 * f^2 + 0.003;
    att_linear = 10^(-alpha_db_km * d / 20);
    taps = [0.75, 0.20 * exp(1j*0.6), 0.05 * exp(-1j*1.1)];
    taps = taps / norm(taps);
    y_mp = filter(taps, 1, x) * att_linear;
    n = (0:numel(x)-1).';
    if size(x, 2) > size(x, 1), n = n.'; end
    doppler = exp(1j * 2 * pi * cfg.fd_hz * n / cfg.fs);
    y_dop = y_mp .* doppler;
    sig_pow = mean(abs(y_dop).^2);
    noise_pow = sig_pow / (10^(snr_db / 10));
    noise = sqrt(noise_pow/2) * (randn(size(y_dop)) + 1j*randn(size(y_dop)));
    y = y_dop + noise;
    h_eff = att_linear * taps(1);
end