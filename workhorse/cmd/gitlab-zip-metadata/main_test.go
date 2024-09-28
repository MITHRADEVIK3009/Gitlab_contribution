package main

import (
	"archive/zip"
	"bytes"
	"io"
	"os"
	"sync"
	"testing"
)

func createValidZipFile(t *testing.T, filename string) {
	buf := new(bytes.Buffer)
	writer := zip.NewWriter(buf)

	f, err := writer.Create("testfile.txt")
	if err != nil {
		t.Fatalf("Failed to create mock ZIP file: %v", err)
	}
	_, err = f.Write([]byte("sample content"))
	if err != nil {
		t.Fatalf("Failed to write to mock ZIP file: %v", err)
	}
	writer.Close()

	err = os.WriteFile(filename, buf.Bytes(), 0644)
	if err != nil {
		t.Fatalf("Failed to create mock ZIP file: %v", err)
	}
}

func runAndCaptureOutput(args []string) (string, string, error) {
	os.Args = append([]string{"gitlab-zip-metadata"}, args...)
	stdoutReader, stdoutWriter, _ := os.Pipe()
	stderrReader, stderrWriter, _ := os.Pipe()

	oldStdout := os.Stdout
	oldStderr := os.Stderr
	os.Stdout = stdoutWriter
	os.Stderr = stderrWriter

	stdoutBuf := new(bytes.Buffer)
	stderrBuf := new(bytes.Buffer)

	var wg sync.WaitGroup
	var mu sync.Mutex

	wg.Add(2)

	go func() {
		defer wg.Done()
		io.Copy(stdoutBuf, stdoutReader)
		mu.Lock()
		os.Stdout = oldStdout
		mu.Unlock()
	}()

	go func() {
		defer wg.Done()
		io.Copy(stderrBuf, stderrReader)
		mu.Lock()
		os.Stderr = oldStderr
		mu.Unlock()
	}()

	stdoutWriter.Close()
	stderrWriter.Close()

	wg.Wait()

	err := run(args)

	return stdoutBuf.String(), stderrBuf.String(), err
}

func TestRun(t *testing.T) {
	tests := []struct {
		name           string
		args           []string
		expectedErr    string
		setupEnv       func()
		expectedStdout string
	}{
		{
			name:        "missing arguments",
			args:        []string{},
			expectedErr: "Usage: gitlab-zip-metadata FILE.ZIP",
		},
		{
			name:        "non-existent file",
			args:        []string{"nonexistent.zip"},
			expectedErr: "zip archive not found",
		},
		{
			name: "valid zip file",
			args: []string{"valid.zip"},
			setupEnv: func() {
				createValidZipFile(t, "valid.zip")
			},
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if tt.setupEnv != nil {
				tt.setupEnv()
				defer os.Remove("valid.zip")
			}

			stdout, _, err := runAndCaptureOutput(tt.args)

			if tt.expectedErr != "" {
				if err == nil || err.Error() != tt.expectedErr {
					t.Errorf("Expected error %q, got %q", tt.expectedErr, err)
				}
			} else if err != nil {
				t.Errorf("Expected no error, got %v", err)
			}

			if tt.expectedStdout != "" {
				if got := stdout; got != tt.expectedStdout {
					t.Errorf("Expected stdout %q, got %q", tt.expectedStdout, got)
				}
			}
		})
	}
}
