clc;
clear all;
close all;


N = 1e5;
b_data = rand(1, N) > 0.5;
b = [b_data];


d = zeros(1,length(b));
for n = 1:length(b)
    if (b(n) == 0)
        d(n) = exp(1j * 0);      % For bit 0 → +1
    elseif (b(n) == 1)
        d(n) = exp(1j * pi);     % For bit 1 → -1
    end
end

bpsk = d;

% Plot BPSK constellation
figure(1);
plot(d, 'o');
axis([-2 2 -2 2]); grid on;
xlabel('Real'); ylabel('Imaginary');
title('BPSK Constellation');

SNR = 0:1:14;
BER1 = [];
SNR1 = [];

for snr_val = SNR
    sigma = sqrt(1/(2*10^(snr_val/10)));
    snbpsk = (real(bpsk) + sigma .* randn(size(bpsk))) ...
           + 1j * (imag(bpsk) + sigma .* randn(size(bpsk))); 
    
    % Plot noisy constellation
    figure(2);
    plot(snbpsk, 'o');
    axis([-2 2 -2 2]); grid on;
    xlabel('Real'); ylabel('Imaginary');
    title(['BPSK Constellation with Noise, SNR = ', num2str(snr_val), ' dB']);
    
    % Receiver decision
    ptr = real(snbpsk) < 0;
    ptr = ptr(:)'; % Ensure row vector
    ptr1 = ptr;
    
    ne = sum(b ~= ptr1);
    BER = ne / N;
    
    BER1 = [BER1 BER];
    SNR1 = [SNR1 snr_val];
end

% Plot BER vs SNR (Simulation)
figure(3);
semilogy(SNR1, BER1, '-*'); grid on;
xlabel('SNR (dB)'); ylabel('BER');
title('Simulation of SNR/BER for BPSK');
legend('BER simulated');

% Theoretical BER for BPSK
SNRdB = 0:1:14;
SNRlin = 10.^(SNRdB / 10);
BER_theory = 0.5 * erfc(sqrt(SNRlin));

% Compare Simulation vs Theory
figure(4);
semilogy(SNR1, BER1, 'b-*', 'LineWidth', 1.5); hold on;
semilogy(SNRdB, BER_theory, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('SNR (dB)'); ylabel('BER');
title('BPSK BER: Simulation vs Theory');
legend('Simulated BER', 'Theoretical BER');


% Parameters
N_q = 1e5; % Number of symbols (QPSK: 2 bits per symbol)
SNR_q = 0:1:14; % Eb/N0 range in dB

% Generate random bits
b_data_q1 = rand(1, N_q) > 0.5; % I channel
b_data_q2 = rand(1, N_q) > 0.5; % Q channel

% QPSK Mapping (Gray-coded)
% 00 -> +1 + j*+1, 01 -> -1 + j*+1
% 10 -> +1 + j*-1, 11 -> -1 + j*-1
d_qpsk = (1 - 2*b_data_q1) + 1j*(1 - 2*b_data_q2);

% Normalize to unit average symbol energy
d_qpsk = d_qpsk / sqrt(2);

% --- Sanity check #1 (no noise) ---
rec_bits_I = real(d_qpsk) < 0;  % I-bit demapping
rec_bits_Q = imag(d_qpsk) < 0;  % Q-bit demapping

if any(rec_bits_I ~= b_data_q1) || any(rec_bits_Q ~= b_data_q2)
    error('Mapping/demapping mismatch BEFORE adding noise.');
end

% Plot ideal QPSK constellation
figure(5);
plot(d_qpsk, 'o');
axis([-2 2 -2 2]); grid on;
xlabel('Real'); ylabel('Imaginary');
title('QPSK Constellation (Ideal)');

% --- BER Simulation ---
BER_q_1 = zeros(1, length(SNR_q));

% Build TX bit vector in I/Q order
bits_tx_q = [b_data_q1(:) b_data_q2(:)].';
bits_tx_q = bits_tx_q(:).';

for idx = 1:length(SNR_q)
    snr_val = SNR_q(idx);

    % Convert Eb/N0 to Es/N0 for QPSK (2 bits/symbol)
    snr_val_es = snr_val + 10*log10(2);

    % AWGN noise standard deviation
    sigma_q = sqrt(1 / (2 * 10^(snr_val_es / 10)));

    % Add complex Gaussian noise
    noisy_qpsk = d_qpsk + sigma_q*(randn(1, N_q) + 1j*randn(1, N_q));
    
    figure(6);
    plot(noisy_qpsk, 'o'); 
    axis([-2 2 -2 2]); grid on;
    xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
    title(['Noisy QPSK Constellation at Eb/N0 = ', num2str(snr_val), ' dB']);
    
    % Demodulate (vectorized)
    rec_bits_I = real(noisy_qpsk) < 0;
    rec_bits_Q = imag(noisy_qpsk) < 0;

    % RX bit vector in same I/Q order
    bits_rx_q = [rec_bits_I(:) rec_bits_Q(:)].';
    bits_rx_q = bits_rx_q(:).';

    % BER
    BER_q_1(idx) = sum(bits_tx_q ~= bits_rx_q) / (2 * N_q);
end

% Plot BER simulation
figure(7);
semilogy(SNR_q, BER_q_1, '-*'); grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER');
title('QPSK BER Simulation');

% Theoretical BER for Gray-coded QPSK (same as BPSK)
SNRdB_q  = 0:1:14;
SNRliN_q = 10.^(SNRdB_q / 10);
BER_q_th = 0.5 * erfc(sqrt(SNRliN_q));

%Compare Simulation vs Theory
figure(8);
semilogy(SNR_q, BER_q_1, 'b-*', 'LineWidth', 1.5); hold on;
semilogy(SNRdB_q, BER_q_th, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('Eb/N0 (dB)'); ylabel('BER');
title('QPSK BER: Simulation vs Theory (Gray Coding)');
legend('Simulated BER', 'Theoretical BER');

figure(9);
semilogy(SNR1, BER1, 'b-*', 'LineWidth', 1.5); hold on; % BPSK simulated
semilogy(SNR_q, BER_q_1, 'g-o', 'LineWidth', 1.5);      % QPSK simulated
semilogy(SNRdB, BER_theory, 'r--', 'LineWidth', 1.5);   % BPSK theory

grid on;
xlabel('Eb/N0 (dB)');
ylabel('BER');
title('BER Comparison: BPSK vs QPSK');
legend('BPSK Simulated', 'QPSK Simulated', ...
       'BPSK and QPSK Theoretical');
