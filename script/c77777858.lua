--Mystic Fauna Guidance
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.reg(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,CATEGORY_SPECIAL_SUMMON,nil,nil,nil,nil,s.tg,s.op)
end
s.listed_series={0x40a}
function s.f(c,e,tp)
 if not (m.face(c) and c:IsType(TYPE_XYZ)) then return false end
 local g=c:GetOverlayGroup()
 return #g>0 and g:IsExists(Card.IsType,1,nil,TYPE_SYNCHRO) and Duel.GetLocationCount(tp,LOCATION_MZONE)>=#g and (#g==1 or not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT))
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);local c=Duel.SelectMatchingCard(tp,s.f,tp,LOCATION_MZONE,0,1,1,nil,e,tp):GetFirst()
 if not c then return end
 local g=c:GetOverlayGroup();local ct=#g
 if Duel.SendtoGrave(g,REASON_EFFECT)==0 then return end
 local sg=g:Filter(function(c) return c:IsLocation(LOCATION_GRAVE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,nil)
 if #sg~=ct or Duel.GetLocationCount(tp,LOCATION_MZONE)<ct or Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=ct then return end
 if not c:IsFaceup() or not c:IsControler(tp) or not c:IsLocation(LOCATION_MZONE) or c:IsDisabled() then return end
 local op=c:IsCode(77777855) and m.deergle or c:IsCode(77777857) and m.hippogrif or c:IsCode(77777856) and m.jagcan(e,tp,c) and function(e,tp) m.jagop(e,tp,c) end
 if op and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.BreakEffect();op(e,tp) end
end
