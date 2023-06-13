# frozen_string_literal: true

require 'spec_helper'

def visit_admin_jobs_page
  visit admin_jobs_path
  wait_for_requests
end

RSpec.describe 'Admin Jobs', :aggregate_failures, feature_category: :continuous_integration do
  include Gitlab::Routing.url_helpers

  before do
    stub_default_url_options(host: 'www.example.com')
  end

  let(:admin) { create(:admin) }

  describe 'GET /admin/jobs', :js do
    using RSpec::Parameterized::TableSyntax

    before do
      sign_in(admin)
      gitlab_enable_admin_mode_sign_in(admin)
    end

    describe 'header tabs' do
      before do
        visit_admin_jobs_page
      end

      context 'with no jobs' do
        where(:test_id, :expected) do
          '[data-testid="jobs-all-tab"]'        | 'All'
          '[data-testid="jobs-all-tab"] .badge' | '0'
          '[data-testid="jobs-finished-tab"]'   | 'Finished'
        end

        with_them do
          it "includes the expected text '#{params[:expected]}' in the element with ID #{params[:test_id]}" do
            expect(page.find(test_id).text).to include(expected)
          end
        end

        it 'updates the content when tab is clicked' do
          page.find('[data-testid="jobs-finished-tab"]').click
          wait_for_requests

          expect(page).to have_content('No jobs to show')
        end

        it 'hiddes the cancel jobs button' do
          expect(page).not_to have_button 'Cancel all jobs'
        end
      end

      context 'with jobs' do
        let_it_be(:pipeline) { create(:ci_pipeline) }
        let_it_be(:pending_job) { create(:ci_build, status: :pending, pipeline: pipeline) }
        let_it_be(:running_job) { create(:ci_build, status: :running, pipeline: pipeline) }
        let_it_be(:success_job) { create(:ci_build, status: :success, pipeline: pipeline) }
        let_it_be(:failed_job) { create(:ci_build, status: :failed, pipeline: pipeline) }

        it "shows job count" do
          expect(page.find('[data-testid="jobs-all-tab"] .badge').text).to include('4')
        end

        it 'shows the cancel jobs button' do
          expect(page).to have_button 'Cancel all jobs'

          click_button 'Cancel all jobs'
          expect(page).to have_button 'Yes, proceed'
          expect(page).to have_button 'Cancel'
          expect(page).to have_content 'Are you sure?'
          expect(page).to have_content "You're about to cancel all running and pending jobs across this instance. " \
                                       "Do you want to proceed?"
        end

        it 'has content on finished tab' do
          page.find('[data-testid="jobs-finished-tab"]').click
          wait_for_requests

          expect(page).not_to have_content('No jobs to show')
          expect(page.all('[data-testid="jobs-table-row"]').count).to eq(2)

          found_job_ids = page.all('[data-testid="job-id-link"]').reduce { |sum, el| sum.text + el.text }
          expect(found_job_ids).to have_content "##{failed_job.id}##{success_job.id}"
        end
      end
    end

    describe 'Empty state' do
      before do
        visit_admin_jobs_page
      end

      it 'renders an empty state' do
        expect(page).to have_content 'Use jobs to automate your tasks'
        expect(page).to have_content 'Jobs are the building blocks of a GitLab CI/CD pipeline. ' \
                                     'Each job has a specific task, like testing code. ' \
                                     'To set up jobs in a CI/CD pipeline, add a CI/CD ' \
                                     'configuration file to your project.'
      end
    end

    describe 'Jobs table' do
      let_it_be(:project) { create(:project, :repository) }
      let_it_be(:runner) { create(:ci_runner) }
      let_it_be(:pipeline) { create(:ci_pipeline, project: project, sha: project.commit.id, ref: 'master') }
      let_it_be(:job) { create(:ci_build, pipeline: pipeline, stage: 'test', runner: runner) }

      shared_examples 'column link' do
        before do
          job.run

          visit_admin_jobs_page
        end

        it 'includes link in element' do
          expect(page.find(test_id)['href']).to include(link)
          expect(page.find(test_id).text).to eq(text)
        end
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="job-runner-link"]' }
        let(:link) { "#{root_url}admin/runners/#{runner.id}" }
        # let(:link) { "admin/runners/#{runner.id}" }
        let(:text) {  runner.description }
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="job-project-link"]' }
        let(:link) { project.web_url }
        let(:text) {  project.full_path }
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="job-ref"]' }
        let(:link) { "#{project.full_path}/-/commits/#{job.ref}" }
        let(:text) { job.ref.to_s }
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="job-id-link"]' }
        let(:link) { "#{project.full_path}/-/jobs/#{job.id}" }
        let(:text) { "##{job.id}" }
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="pipeline-id"]' }
        let(:link) { "#{project.full_path}/-/pipelines/#{pipeline.id}" }
        let(:text) { "##{pipeline.id}" }
      end

      it_behaves_like 'column link' do
        let(:test_id) { '[data-testid="job-sha"]' }
        let(:link) { "#{project.full_path}/-/commit/#{job.sha}" }
        let(:text) { job.sha[0..7].to_s }
      end
    end
  end

  describe 'when user is not logged in' do
    it 'redirects the user to sign_in and displays the flash alert' do
      visit admin_jobs_path
      wait_for_requests

      expect(page).to have_content('You need to sign in or sign up before continuing.')
      expect(page).to have_current_path("/users/sign_in")
    end
  end
end
