#pragma once

// Smooth 2D lines and shapes for the world editor's handles. Everything is cut into one pixel wide strips
// with soft ends and handed to the UI renderer as flat rectangles. All coordinates are screen pixels.

#include <algorithm>
#include <cmath>
#include <vector>

class CGizmoCanvas
{
public:
	struct Point { float x, y; };

	CGizmoCanvas(float width, float height, float toUiX, float toUiY)
		: m_width(width), m_height(height), m_toUiX(toUiX), m_toUiY(toUiY) {}

	static Point	P(float x, float y) { Point p = {x, y}; return p; }

	// Convex polygon, points in order.
	void Polygon(const Point* p, int count, DWORD color)
	{
		float left = p[0].x, right = p[0].x, top = p[0].y, bottom = p[0].y;
		for (int i = 1; i < count; ++i)
		{
			left = min(left, p[i].x); right = max(right, p[i].x);
			top = min(top, p[i].y); bottom = max(bottom, p[i].y);
		}
		if (right < 0.0f || bottom < 0.0f || left > m_width || top > m_height)
			return;
		// Strips across the short side keep the long edges smooth.
		bool columns = right - left > bottom - top;
		float from = columns ? left : top, to = columns ? right : bottom;
		int first = (int)floorf(max(from, 0.0f)), last = (int)ceilf(min(to, columns ? m_width : m_height));
		for (int s = first; s < last; ++s)
		{
			float cover = min(to, s + 1.0f) - max(from, (float)s);
			if (cover <= 0.0f)
				continue;
			float at = min(max(s + 0.5f, from + 0.001f), to - 0.001f), a = 1e9f, b = -1e9f;
			for (int i = 0; i < count; ++i)
			{
				const Point& u = p[i];
				const Point& v = p[(i + 1) % count];
				float u0 = columns ? u.x : u.y, v0 = columns ? v.x : v.y;
				if ((u0 <= at) == (v0 <= at))
					continue;
				float u1 = columns ? u.y : u.x, v1 = columns ? v.y : v.x;
				float cut = u1 + (v1 - u1) * (at - u0) / (v0 - u0);
				a = min(a, cut);
				b = max(b, cut);
			}
			if (b > a)
				Strip(columns, s, a, b, color, min(cover, 1.0f));
		}
	}

	void Line(Point a, Point b, float thickness, DWORD color)
	{
		float dx = b.x - a.x, dy = b.y - a.y, length = sqrtf(dx * dx + dy * dy);
		if (length < 0.01f)
			return;
		if (!Clip(a, b, thickness + 2.0f))
			return;
		float nx = -dy / length * thickness * 0.5f, ny = dx / length * thickness * 0.5f;
		Point q[4] = {P(a.x + nx, a.y + ny), P(b.x + nx, b.y + ny), P(b.x - nx, b.y - ny), P(a.x - nx, a.y - ny)};
		Polygon(q, 4, color);
	}

	void Circle(Point c, float radius, DWORD color)
	{
		Point q[20];
		for (int i = 0; i < 20; ++i)
			q[i] = P(c.x + radius * cosf(i * 0.314159f), c.y + radius * sinf(i * 0.314159f));
		Polygon(q, 20, color);
	}

	void Box(float left, float top, float right, float bottom, DWORD color)
	{
		Point q[4] = {P(left, top), P(right, top), P(right, bottom), P(left, bottom)};
		Polygon(q, 4, color);
	}

	void Frame(float left, float top, float right, float bottom, float thickness, DWORD color)
	{
		Box(left, top, right, top + thickness, color);
		Box(left, bottom - thickness, right, bottom, color);
		Box(left, top + thickness, left + thickness, bottom - thickness, color);
		Box(right - thickness, top + thickness, right, bottom - thickness, color);
	}

	// Arrow head with its tip at "tip", pointing along the unit vector (dx, dy).
	void Head(Point tip, float dx, float dy, float length, float half, DWORD color)
	{
		Point q[3] = {tip, P(tip.x - dx * length - dy * half, tip.y - dy * length + dx * half),
					  P(tip.x - dx * length + dy * half, tip.y - dy * length - dx * half)};
		Polygon(q, 3, color);
	}

	void Flush()
	{
		if (!m_rects.empty())
		{
			// These are the first shapes of a frame. The renderer then already claims the type FLAT but still holds
			// the shader of the last frame, and only a real change of the type selects a shader.
			g_ruUIRenderer->SetEffectType(ru2DFXTYPE_BLIT);
			g_ruUIRenderer->SetEffectType(ru2DFXTYPE_FLAT);
			g_ruUIRenderer->SetEffectParameter(ru2DFXPARAM_ROTATE, ru2DROTATE_NONE);
			g_ruUIRenderer->Submit((INT32)m_rects.size(), &m_rects[0], &m_rects[0], &m_colors[0]);
		}
		m_rects.clear();
		m_colors.clear();
	}

private:
	static DWORD Fade(DWORD color, float amount)
	{
		DWORD alpha = (DWORD)((color >> 24) * amount + 0.5f);
		return (color & 0x00FFFFFF) | (alpha << 24);
	}

	void Rect(bool columns, int s, float a, float b, DWORD color)
	{
		if ((color >> 24) == 0 || b <= a)
			return;
		if (columns)
			m_rects.push_back(CRuRectangle(s * m_toUiX, a * m_toUiY, (s + 1) * m_toUiX, b * m_toUiY));
		else
			m_rects.push_back(CRuRectangle(a * m_toUiX, s * m_toUiY, b * m_toUiX, (s + 1) * m_toUiY));
		m_colors.push_back(color);
	}

	void Strip(bool columns, int s, float a, float b, DWORD color, float cover)
	{
		a = max(a, 0.0f);
		b = min(b, columns ? m_height : m_width);
		if (b <= a)
			return;
		float fa = floorf(a), fb = floorf(b);
		if (fa == fb)
		{
			Rect(columns, s, fa, fa + 1.0f, Fade(color, cover * (b - a)));
			return;
		}
		Rect(columns, s, fa, fa + 1.0f, Fade(color, cover * (fa + 1.0f - a)));
		Rect(columns, s, fa + 1.0f, fb, Fade(color, cover));
		Rect(columns, s, fb, fb + 1.0f, Fade(color, cover * (b - fb)));
	}

	// Cuts the line to the screen (plus a margin); false when nothing is left.
	bool Clip(Point& a, Point& b, float margin) const
	{
		float t0 = 0.0f, t1 = 1.0f, dx = b.x - a.x, dy = b.y - a.y;
		float p[4] = {-dx, dx, -dy, dy};
		float q[4] = {a.x + margin, m_width + margin - a.x, a.y + margin, m_height + margin - a.y};
		for (int i = 0; i < 4; ++i)
		{
			if (fabsf(p[i]) < 1e-6f)
			{
				if (q[i] < 0.0f)
					return false;
				continue;
			}
			float t = q[i] / p[i];
			if (p[i] < 0.0f)
				t0 = max(t0, t);
			else
				t1 = min(t1, t);
		}
		if (t0 >= t1)
			return false;
		Point start = a;
		a = P(start.x + dx * t0, start.y + dy * t0);
		b = P(start.x + dx * t1, start.y + dy * t1);
		return true;
	}

	float						m_width, m_height, m_toUiX, m_toUiY;
	std::vector<CRuRectangle>	m_rects;
	std::vector<DWORD>			m_colors;
};
