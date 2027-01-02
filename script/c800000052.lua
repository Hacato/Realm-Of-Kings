--Graysentry the Guard of Grayscale
Duel.LoadScript("grayscale-utility.lua")
local s,id=GetID()
local p=Grayscale
function s.initial_effect(c)
 local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_CANNOT_BE_LINK_MATERIAL,nil,nil,nil,EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE);e:SetValue(p.linklimit)
 p.effect(c,0,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_HAND,{id,0},CATEGORY_SPECIAL_SUMMON,nil,p.pure,nil,p.selftg,p.selfop)
 p.effect(c,1,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,{id,1},CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,nil,s.xtg,s.xop)
 p.effect(c,2,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_GRAVE,{id,2},CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,s.gcon,p.discard,p.selftg,p.selfop)
end
s.listed_series={0x2410}
function s.gcon(e,tp,eg) return eg:IsExists(function(c) return p.link(c) and c:IsControler(tp) end,1,nil) end
function s.nativefilter(xc,mg)
 return xc:IsType(TYPE_XYZ) and xc:IsSetCard(p.SET) and mg:IsExists(function(c) return p.face(c) and xc:IsXyzSummonable(c,mg) end,1,nil)
end
function s.xfilter(xc,mg,tp,e)
 if not xc:IsSetCard(p.SET) or not xc:IsType(TYPE_XYZ) then return false end
 return s.nativefilter(xc,mg) or (xc:IsCode(800000071) and xc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) and p.alt_can(xc,tp))
end
function s.xtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 if chk==0 then return Duel.IsExistingMatchingCard(s.xfilter,tp,LOCATION_EXTRA,0,1,nil,mg,tp,e) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.xop(e,tp)
 local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local xc=Duel.SelectMatchingCard(tp,s.xfilter,tp,LOCATION_EXTRA,0,1,1,nil,mg,tp,e):GetFirst()
 if not xc then return end
 local native=s.nativefilter(xc,mg)
 local alternate=xc:IsCode(800000071) and p.alt_can(xc,tp) and xc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
 if alternate and (not native or Duel.SelectYesNo(tp,aux.Stringid(800000071,3))) then
  local sg=p.alt_select(xc,tp)
  if #sg~=2 then return end
  xc:SetMaterial(sg);Duel.Overlay(xc,sg,false)
  if Duel.SpecialSummon(xc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then xc:CompleteProcedure() end
 elseif native then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
  local mc=mg:FilterSelect(tp,function(c) return p.face(c) and xc:IsXyzSummonable(c,mg) end,1,1,nil):GetFirst()
  if mc then Duel.XyzSummon(tp,xc,mc,mg) end
 end
end
