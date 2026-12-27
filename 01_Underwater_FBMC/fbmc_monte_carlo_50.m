clear; clc;

SNR_dB = 0:4:24;
num_runs = 50;
M = 4;                  % QPSK-equivalent OQAM
num_subcarriers = 64;
bits_per_run = num_subcarriers * log2(M) * 8;

chan_cfg = struct('freq_khz', 15, 'dist_km', 2.0, 'fd_hz', 12, 'fs', 48000);
BER_FBMC = zeros(size(SNR_dB));

rng(42); % Reproducible runs
for i = 1:numel(SNR_dB)
    err_sum = 0;
    tot_bits = 0;
    for r = 1:num_runs
        tx_bits = randi([0 1], bits_per_run, 1);
        rx_bits = fbmc_oqam_tx_rx(tx_bits, M, num_subcarriers, SNR_dB(i), chan_cfg);
        err_sum = err_sum + sum(tx_bits ~= rx_bits);
        tot_bits = tot_bits + numel(tx_bits);
    end
    BER_FBMC(i) = err_sum / tot_bits;
    fprintf('SNR = %2d dB | BER_FBMC = %.4e\n', SNR_dB(i), BER_FBMC(i));
end

save('fbmc_results.mat', 'SNR_dB', 'BER_FBMC', 'chan_cfg');

figure;
semilogy(SNR_dB, BER_FBMC, '-o', 'LineWidth', 1.8);
grid on;
xlabel('SNR (dB)');
ylabel('BER');
title('FBMC-OQAM (PHYDYAS) over Underwater Channel (50 Runs)');