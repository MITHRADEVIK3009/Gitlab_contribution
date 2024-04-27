package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	dir := "." // Directory to search (current directory in this case)
	files, err := listGoFilesWithoutTest(dir)
	if err != nil {
		fmt.Println("Error:", err)
		return
	}

	fmt.Println("Go files without corresponding _test files:")
	for _, file := range files {
		fmt.Println(file)
	}
}

func listGoFilesWithoutTest(dir string) ([]string, error) {
	var goFilesWithoutTest []string
	testFiles := make(map[string]bool)

	// Walk through the directory and its subdirectories to collect test files
	err := filepath.Walk(dir, func(path string, info os.FileInfo, err error) error {
		if err != nil {
			return err
		}

		if strings.HasSuffix(info.Name(), "_test.go") && !info.IsDir() {
			testFiles[info.Name()[:len(info.Name())-len("_test.go")]+".go"] = true
		}
		return nil
	})
	if err != nil {
		return nil, err
	}

	// Walk through the directory again to find Go files without corresponding test files
	err = filepath.Walk(dir, func(path string, info os.FileInfo, err error) error {
		if err != nil {
			return err
		}

		if strings.HasSuffix(info.Name(), ".go") && !info.IsDir() {
			if _, exists := testFiles[info.Name()]; !exists {
				goFilesWithoutTest = append(goFilesWithoutTest, path)
			}
		}
		return nil
	})

	if err != nil {
		return nil, err
	}

	return goFilesWithoutTest, nil
}
