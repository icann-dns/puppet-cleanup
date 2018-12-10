require 'spec_helper'

describe 'cleanup' do
  let(:node) { 'cleanup.example.com' }
  let(:params) do
    {
      files: ['/foo/bar'],
      directories: ['/foobar'],
      cronjobs: ['foobar'],
      packages: ['foobar'],
    }
  end

  # Puppet::Util::Log.level = :debug
  # Puppet::Util::Log.newdestination(:console)
  # This will need to get moved
  # it { pp catalogue.resources }
  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      if facts[:kernel] == 'Linux'
        let(:package_ensure) { 'purged' }
      else
        let(:package_ensure) { 'absent' }
      end
      describe 'check default config' do
        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/foo/bar').with_ensure('absent').with_force(nil) }
        it { is_expected.to contain_file('/foobar').with_ensure('absent').with_force(true) }
        it { is_expected.to contain_cron('foobar').with_ensure('absent') }
        it { is_expected.to contain_package('foobar').with_ensure(package_ensure) }
        if facts[:os]['name'] == 'Ubuntu' && facts[:os]['release']['major'] != '14.04'
          it do
            is_expected.to contain_file(
              '/etc/default/unbound',
            ).with_ensure('absent')
          end
        end
      end
      describe 'Change Defaults' do
        context 'files' do
          before(:each) { params.merge!(files: ['/foo', '/bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_file('/foo').with_ensure('absent').with_force(nil) }
          it { is_expected.to contain_file('/bar').with_ensure('absent').with_force(nil) }
        end
        context 'directories' do
          before(:each) { params.merge!(directories: ['/foo', '/bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_file('/foo').with_ensure('absent').with_force(true) }
          it { is_expected.to contain_file('/bar').with_ensure('absent').with_force(true) }
        end
        context 'cronjobs' do
          before(:each) { params.merge!(cronjobs: ['foo', 'bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_cron('foo').with_ensure('absent') }
          it { is_expected.to contain_cron('bar').with_ensure('absent') }
        end
        context 'packages' do
          before(:each) { params.merge!(packages: ['foo', 'bar']) }
          it { is_expected.to compile }
          it { is_expected.to contain_package('foo').with_ensure(package_ensure) }
          it { is_expected.to contain_package('bar').with_ensure(package_ensure) }
        end
      end
      describe 'check bad type' do
        context 'files' do
          before(:each) { params.merge!(files: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'directories' do
          before(:each) { params.merge!(directories: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'cronjobs' do
          before(:each) { params.merge!(cronjobs: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
        context 'packages' do
          before(:each) { params.merge!(packages: true) }
          it { is_expected.to raise_error(Puppet::Error) }
        end
      end
    end
  end
end
