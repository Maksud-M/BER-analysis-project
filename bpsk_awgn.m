clc;
clear all;
close all;

N = 1024;
b_data = rand(1,N) > 0.5;
b = [b_data];

d = zeros(1,length(b));
for n=1:length(b)
    if(b(n)== 0)
        d(n)=exp(j*2*pi);
    end
        if(b(n)==1)
            d(n)=exp(j*pi);
        end
end

bpsk = d;
figure(1);
plot(d,'o');
axis([-2 2 -2 2]);
grid on;
xlabel('real');
ylabel('imaginary');
title('BPSK constellation');

SNR = 0:24;
BER1 = [];
SNR1 =[];

for SNR=0:length(SNR)
    sigma = sqrt(10.0^(-SNR/10.0));
    snbpsk = (real(bpsk)+sigma.*randn(size(bpsk)))+i.*(imag(bpsk)+sigma.*randn(size(bpsk)));
    
    figure(2);
    plot(snbpsk,'o');
    axis([-2 2 -2 2]);
    grid on;
    xlabel('real');
    ylabel('imaginary');
    title('BPSK constellation with noise');
    
    
    %received value
    r = snbpsk;
    ptr = [real(r)<0];
    ptr = ptr(:)';
    ptr1 = ptr;
    
    ne = sum(b~=ptr1);
    BER = ne/N;
    BER1 = [BER1 BER];
    SNR1 = [SNR1 SNR];
end

figure(3);
semilogy(SNR1, BER1,'-*');
grid on;
xlabel('SNR');
ylabel('BER');
title('Simulation of SNR/BER for BPSK');
legend('BER simulated');


SNRdB = 0:24;  
SNRlin = 10.^(SNRdB/10);  
BER_theory = 0.5 * erfc(sqrt(SNRlin));  % erfc() = complementary error function


figure(4);
semilogy(SNR1, BER1, 'b-*', 'LineWidth', 1.5); hold on;
semilogy(SNRdB, BER_theory, 'r--', 'LineWidth', 1.5);
grid on;
xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');
title('BPSK BER: Simulation vs Theory');
legend('Simulated BER', 'Theoretical BER');


    