# Copyright (C) 2026 Heptazhou <zhou@0h7z.com>
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, version 3.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

using Exts
using Pkg.Versions: VersionRange
using TOML: TOML

const version(x::String) = occursin(r"[^-.*\d\s]", x) ? x : VersionRange(x)
const toml = Fix1(TOML.print, string)
const Base.String(x::VersionRange) = string(x)
const Base.isless(x::VersionRange, y::VersionRange) = begin
	xmin, xmax = x.lower.t, x.upper.t
	ymin, ymax = y.lower.t, y.upper.t
	#
	xmax ≡ xmin && (xmax = xmin[(begin:begin)])
	ymax ≡ ymin && (ymax = ymin[(begin:begin)])
	ymin > xmin || (ymin ≡ xmin && ymax > xmax)
end

for (path, ds, fs) ∈ Exts.walkdir(".")
	(path == "./") && continue
	for f ∈ filter!(endswith(".toml"), fs)
		d = ODict{Union{String, VersionRange}, Union{String, Dict}}()
		for (s, t) ∈ TOML.parsefile(path * f)::Dict{String, Any}
			!(t isa String) && for (k, v) ∈ t::Dict{String, Any}
				t[k] = version.(v::Union{Vector{String}, String})
			end
			d[version(s)] = t
		end
		write(path * f, sprint(io -> toml(io, d; sorted = true)))
	end
end

