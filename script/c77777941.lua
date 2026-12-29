--Mystic Fauna Beastgle
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,m.mon,2,2)
 local f=function(c) return c:IsRace(RACE_BEAST) and c:IsLevel(1) end
 local z=function(e,tp) return e:GetHandler():GetLinkedZone(tp)&0x1f end
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,{1,id},function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end,nil,m.sptg(LOCATION_DECK,f,z),function(e,tp)
  if (m.spop(LOCATION_DECK,f,z)(e,tp) or 0)>0 then
   m.apply(e,tp,EFFECT_CANNOT_SPECIAL_SUMMON,1,0,function(e,c) return not c:IsRace(RACE_BEAST) end,nil,RESET_PHASE|PHASE_END,EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
  end
 end)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_MZONE,2,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET,{1,{id,1}},function(e,tp,eg) return eg:IsExists(function(c) return c:IsControler(tp) and m.face(c) and c:IsSummonType(SUMMON_TYPE_XYZ) end,1,nil) end,nil,s.sptg,s.spop)
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,EFFECT_FLAG_CARD_TARGET,{1,{id,2}},nil,nil,s.mtg,s.mop)
end
s.listed_series={0x40a}
function s.f(c,e,tp) return m.spfilter(c,e,tp,m.mon) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.f(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end end
function s.movef(c) return m.face(c) end
function s.mtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.movef(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.movef,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,s.movef,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.mop(e,tp)
 local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local seq=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0)>>0
 for i=0,4 do if seq==1<<i then Duel.MoveSequence(tc,i);break end end
end
