package artifacts

import (
	"os"
	"testing"

	"gitlab.com/gitlab-org/labkit/log"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/testhelper"
)

func TestMain(m *testing.M) {
	t := new(testing.T)
	if err := testhelper.BuildExecutables(t); err != nil {
		log.WithError(err).Fatal()
	}

	os.Exit(m.Run())

}
