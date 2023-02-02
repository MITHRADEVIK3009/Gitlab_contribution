# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Admin Jobs', feature_category: :continuous_integration do
  before do
    admin = create(:admin)
    sign_in(admin)
    gitlab_enable_admin_mode_sign_in(admin)
  end

  describe 'GET /admin/jobs' do
    let_it_be(:filter_selector) { '[data-testid="filtered-search-input"]' }
    let_it_be(:pipeline) { create(:ci_pipeline) }

    shared_examples 'switch tab' do |path, tab_selector, tab_text, links_count, is_all_tab|
      context 'when there are jobs' do
        let_it_be(:pending_job) { create(:ci_build, pipeline: pipeline, status: :pending) }
        let_it_be(:running_job) { create(:ci_build, pipeline: pipeline, status: :running) }
        let_it_be(:success_job) { create(:ci_build, pipeline: pipeline, status: :success) }
        let_it_be(:failed_job) { create(:ci_build, pipeline: pipeline, status: :failed) }
        let_it_be(:canceled_job) { create(:ci_build, pipeline: pipeline, status: :canceled) }

        it 'shows the jobs', :js do
          visit admin_jobs_path(**path)

          expect(page).to have_selector(tab_selector, text: tab_text)
          expect(page.all('[data-testid="job-id-link"]').size).to eq(links_count)
          expect(page).to have_button 'Cancel all jobs'

          click_button 'Cancel all jobs'
          expect(page).to have_button 'Yes, proceed'
          expect(page).to have_content 'Are you sure?'
        end
      end

      context 'when there are no jobs in tab "all"', if: is_all_tab do
        it 'shows a message', :js do
          visit admin_jobs_path(path)

          expect(page).to have_selector(tab_selector, text: tab_text)
          expect(page).to have_content('Use jobs to automate your tasks')
          expect(page).to have_selector(filter_selector)
          expect(page).not_to have_button 'Cancel all jobs'
        end
      end

      context 'when there are no jobs in any other tab', if: !is_all_tab do
        let_it_be(:other_job) { create(:ci_build, pipeline: pipeline, status: :scheduled) }

        it 'shows a message', :js do
          visit admin_jobs_path(path)

          expect(page).to have_selector(tab_selector, text: tab_text)
          expect(page).to have_content('No jobs to show')
          expect(page).to have_no_selector(filter_selector)
          expect(page).not_to have_button 'Cancel all jobs'
        end
      end
    end

    context 'tabs and jobs' do
      it_behaves_like 'switch tab', {}, '[data-testid="jobs-all-tab"]', 'All', 5, true
      it_behaves_like 'switch tab', { scope: :pending }, '[data-testid="jobs-pending-tab"]', 'Pending', 1, false
      it_behaves_like 'switch tab', { scope: :running }, '[data-testid="jobs-running-tab"]', 'Running', 1, false
      it_behaves_like 'switch tab', { scope: :finished }, '[data-testid="jobs-finished-tab"]', 'Finished', 3, false
    end
  end
end
