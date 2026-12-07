/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

import xtract.*;

public class test {
    public static void main(String[] args) {

        try {
            System.loadLibrary("jxtract");
        }
        catch (UnsatisfiedLinkError e) {
            System.out.println("Failed to load the library \"jxtract\"");
            System.out.println(e.toString());
            System.exit(1);
        }

        System.out.println("\nRunning libxtract Java bindings test...\n");

        int len = 8;

        doubleArray a = new doubleArray(len);
        StringBuilder temp = new StringBuilder();

        for (int i = 0; i < len; i++) {
            a.setitem(i, 2.0 * i);
            if (i > 0) temp.append(", ");
            temp.append(2.0 * i);
        }

        double[] meanResult = new double[1];
        xtract.xtract_mean(null, a.cast(), len, null, meanResult);
        double mean = meanResult[0];
        System.out.printf("The mean of %s is: %.2f%n", temp, mean);

        doubleArray argv = new doubleArray(1);
        argv.setitem(0, mean);

        double[] varianceResult = new double[1];
        xtract.xtract_variance(null, a.cast(), len,
                xtract.doublea_to_voidp(argv.cast()), varianceResult);
        System.out.printf("The variance is %.2f%n", varianceResult[0]);

        System.out.println("Computing spectrum...");

        doubleArray specArgv = new doubleArray(1);
        specArgv.setitem(0, 44100.0 / len);

        SWIGTYPE_p_xtract_context_ ctx = xtract.xtract_context_new(len);

        doubleArray complexSpectrum = new doubleArray(len);
        doubleArray result = new doubleArray(len);
        xtract.xtract_spectrum(ctx, a.cast(), len, null, complexSpectrum.cast());
        xtract.xtract_magnitude_spectrum(ctx, complexSpectrum.cast(), len,
                xtract.doublea_to_voidp(specArgv.cast()), result.cast());
        xtract.xtract_context_delete(ctx);

        for (int i = 0; i < len; i++) {
            System.out.println(result.getitem(i));
        }

        System.out.println("Computing the log energy a filter passes...");

        double[] gainValues = {0.5, 0.25, 2.0, 1.0};
        double[] coefficientValues = {1.0, 2.0, 3.0, 4.0};
        doubleArray gains = new doubleArray(4);
        doubleArray coefficients = new doubleArray(4);
        for (int i = 0; i < 4; i++) {
            gains.setitem(i, gainValues[i]);
            coefficients.setitem(i, coefficientValues[i]);
        }

        SWIGTYPE_p_xtract_filterbank_ filterbank = xtract.xtract_init_filterbank(8, 1, gains.cast());
        doubleArray energy = new doubleArray(1);
        xtract.xtract_mel_spectrogram(null, coefficients.cast(), 4,
                xtract.filterbank_to_voidp(filterbank), energy.cast());
        xtract.xtract_free_filterbank(filterbank);

        System.out.printf("The log energy is %.4f%n", energy.getitem(0));

        if (!(Math.abs(energy.getitem(0) - Math.log(11.0)) <= 1e-12)) {
            System.exit(1);
        }

        gains.delete();
        coefficients.delete();
        energy.delete();

        System.out.println("Applying a window...");

        SWIGTYPE_p_xtract_window_ window = xtract.xtract_init_window(4, xtract_window_types_.XTRACT_HANN.swigValue());
        doubleArray frame = new doubleArray(4);
        doubleArray windowed = new doubleArray(4);
        for (int i = 0; i < 4; i++) {
            frame.setitem(i, 1.0);
        }
        int applied = xtract.xtract_windowed(null, frame.cast(), 4, xtract.window_to_voidp(window), windowed.cast());
        int shorter = xtract.xtract_windowed(null, frame.cast(), 3, xtract.window_to_voidp(window), windowed.cast());
        xtract.xtract_free_window(window);

        System.out.printf("The second windowed value is %.4f%n", windowed.getitem(1));

        if (applied != xtract_return_codes_.XTRACT_SUCCESS.swigValue()
                || shorter != xtract_return_codes_.XTRACT_BAD_STATE.swigValue()
                || !(Math.abs(windowed.getitem(1) - 0.75) <= 1e-12)) {
            System.exit(1);
        }

        frame.delete();
        windowed.delete();

        System.out.println("Applying a DCT table...");

        SWIGTYPE_p_xtract_dct_table_ table = xtract.xtract_init_dct(4);
        doubleArray samples = new doubleArray(4);
        doubleArray coefficientsOfTable = new doubleArray(4);
        for (int i = 0; i < 4; i++) {
            samples.setitem(i, 1.0);
        }
        int transformed = xtract.xtract_dct(null, samples.cast(), 4, xtract.dct_table_to_voidp(table), coefficientsOfTable.cast());
        int shorterThanTable = xtract.xtract_dct(null, samples.cast(), 3, xtract.dct_table_to_voidp(table), coefficientsOfTable.cast());
        xtract.xtract_free_dct(table);

        System.out.printf("The first coefficient is %.4f%n", coefficientsOfTable.getitem(0));

        if (transformed != xtract_return_codes_.XTRACT_SUCCESS.swigValue()
                || shorterThanTable != xtract_return_codes_.XTRACT_BAD_STATE.swigValue()
                || !(Math.abs(coefficientsOfTable.getitem(0) - 4.0) <= 1e-12)) {
            System.exit(1);
        }

        samples.delete();
        coefficientsOfTable.delete();

        System.out.println("Testing stateful functions...");

        int N = 4;
        SWIGTYPE_p_xtract_last_n_state_ state = xtract.xtract_last_n_state_new(N);
        doubleArray lastN = new doubleArray(N);
        for (int i = 0; i < N; i++) lastN.setitem(i, 0.0);

        doubleArray data = new doubleArray(1);
        data.setitem(0, 42.0);
        /* N.B. data is a single sample; N is the window size, not the size of data */
        xtract.xtract_last_n(null, data.cast(), N, xtract.last_n_state_to_voidp(state), lastN.cast());
        System.out.printf("last_n after one value: %.1f%n", lastN.getitem(N - 1));

        data.setitem(0, 99.0);
        xtract.xtract_last_n(null, data.cast(), N, xtract.last_n_state_to_voidp(state), lastN.cast());
        System.out.printf("last_n after two values: %.1f, %.1f%n",
                lastN.getitem(N - 2), lastN.getitem(N - 1));

        xtract.xtract_last_n_state_delete(state);
        data.delete();
        lastN.delete();

        System.out.println("Reading a descriptor...");

        int feature = xtract.xtract_feature_by_name("spectral_centroid");
        xtract_function_descriptor_t descriptor = xtract.xtract_descriptor(feature);
        if (feature != xtract_features_.XTRACT_SPECTRAL_CENTROID.swigValue()
                || !descriptor.getName().equals("spectral_centroid")) {
            System.out.println("The spectral centroid is not found by its name");
            System.exit(1);
        }
        System.out.printf("%s: %s%n", descriptor.getTitle(), descriptor.getDescription());

        System.out.println("\nFinished!\n");

        a.delete();
        argv.delete();
        specArgv.delete();
        complexSpectrum.delete();
        result.delete();
    }
}
