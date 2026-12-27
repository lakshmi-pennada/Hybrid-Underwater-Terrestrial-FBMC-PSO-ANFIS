function [bits_hat, tx_sig] = fbmc_oqam_tx_rx(bits, M, num_subcarriers, snr_db, chan_cfg)
% Clean FBMC-OQAM TX/RX with PHYDYAS-inspired scaling & 1-tap equalization
    if nargin < 5 || isempty(chan_cfg)
        chan_cfg = struct('freq_khz', 15, 'dist_km', 2.0, 'fd_hz', 12, 'fs', 48000);
    end

    k_bits = log2(M);
    if mod(k_bits, 2) ~= 0
        error('Use even log2(M), e.g., M=4 (QPSK) or M=16.');
    end

    % PHYDYAS prototype filter normalization factor (K = 4)
    H = [1, 0.971960, sqrt(2)/2, 0.235147];
    phy_gain = sqrt(sum(H.^2));

    n_sym = num_subcarriers;
    bits_per_block = n_sym * k_bits;
    num_blocks = ceil(numel(bits) / bits_per_block);
    bits_pad = [bits(:); zeros(num_blocks * bits_per_block - numel(bits), 1)];

    sym_idx = bi2de(reshape(bits_pad, k_bits, []).', 'left-msb');
    qam_sym = qammod(sym_idx, M, 'UnitAveragePower', true, 'InputType', 'integer');
    qam_mat = reshape(qam_sym, n_sym, num_blocks);

    % OQAM staggered symbol mapping (even/odd time slots)
    tx_blocks = zeros(n_sym, num_blocks);
    m = (0:n_sym-1).';
    for t = 1:num_blocks
        phase_rot = exp(1j * pi/2 * mod(m + t, 2));
        re_s = real(qam_mat(:, t));
        im_s = imag(qam_mat(:, t));
        tx_blocks(:, t) = (re_s + 1j * im_s) .* phase_rot;
    end

    % Multicarrier synthesis with PHYDYAS power scaling
    tx_time = ifft(tx_blocks, n_sym, 1) * sqrt(n_sym) / phy_gain;
    tx_sig = tx_time(:);

    % Channel + Doppler compensation
    [rx_sig, h_eff] = underwater_channel(tx_sig, snr_db, chan_cfg);
    n_rx = (0:numel(rx_sig)-1).';
    rx_sig = rx_sig .* exp(-1j * 2 * pi * chan_cfg.fd_hz * n_rx / chan_cfg.fs);

    % Receiver FFT + 1-tap equalization + OQAM de-rotation
    rx_blocks = reshape(rx_sig(1:numel(tx_sig)), n_sym, num_blocks);
    rx_spec = fft(rx_blocks, n_sym, 1) / sqrt(n_sym) * phy_gain;

    if abs(h_eff) > 1e-9
        rx_spec = rx_spec ./ h_eff;
    end

    rx_qam = zeros(n_sym, num_blocks);
    for t = 1:num_blocks
        phase_rot = exp(1j * pi/2 * mod(m + t, 2));
        eq_col = rx_spec(:, t) ./ phase_rot;
        rx_qam(:, t) = real(eq_col) + 1j * imag(eq_col);
    end

    sym_hat = qamdemod(rx_qam(:), M, 'UnitAveragePower', true, 'OutputType', 'integer');
    bits_hat_mat = de2bi(sym_hat, k_bits, 'left-msb').';
    bits_hat = bits_hat_mat(:);
    bits_hat = bits_hat(1:numel(bits));
end