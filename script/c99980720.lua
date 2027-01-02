--HN Ultradimensional Infusion
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 -- Preserve the native Xyz procedure, extending only the material pool of HN
 -- Xyz monsters while this player's resolved effect and HN Field Spell coexist.
 aux.GlobalCheck(s,function()
  local prior=Xyz.GetMaterials
  Xyz.GetMaterials=function(tp,xyz)
   local g=prior(tp,xyz)
   if xyz:IsSetCard(0x998) and Duel.GetFlagEffect(tp,id)>0 and s.field(tp) then
    g:Merge(Duel.GetMatchingGroup(s.mat,tp,LOCATION_HAND+LOCATION_EXTRA,0,xyz))
   end
   return g
  end
 end)
end
function s.mat(c) return c:IsMonster() and c:IsSetCard(0x998) and (c:IsLocation(LOCATION_HAND) or (c:IsLocation(LOCATION_EXTRA) and c:IsFaceup())) end
function s.filt(c) return c:IsSetCard(0x998) and c:IsType(TYPE_FIELD) and c:IsAbleToHand() end
function s.mon(c) return c:IsSetCard(0x998) and c:IsMonster() and c:IsAbleToHand() end
function s.field(tp)
 local c=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
 return c and c:IsFaceup() and c:IsSetCard(0x998) and c:IsType(TYPE_FIELD)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filt,tp,LOCATION_DECK,0,1,nil) or (s.field(tp) and Duel.IsExistingMatchingCard(s.mon,tp,LOCATION_DECK,0,1,nil)) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 local b1=Duel.IsExistingMatchingCard(s.filt,tp,LOCATION_DECK,0,1,nil)
 local b2=s.field(tp) and Duel.IsExistingMatchingCard(s.mon,tp,LOCATION_DECK,0,1,nil)
 if b1 or b2 then
  local opt=0
  if b1 and b2 then opt=Duel.SelectOption(tp,aux.Stringid(id,0),aux.Stringid(id,1)) elseif b2 then opt=1 end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,opt==0 and s.filt or s.mon,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
 Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
 -- The original CPU monsters' printed Level 4-as-Xyz-material effects
 -- normally operate only on field; extend those same effects to the hand
 -- while the newly permitted hand material route is available.
 local l=Effect.CreateEffect(e:GetHandler())
 l:SetType(EFFECT_TYPE_FIELD)
 l:SetCode(EFFECT_XYZ_LEVEL)
 l:SetTargetRange(LOCATION_HAND,0)
 l:SetCondition(function() return s.field(tp) end)
 l:SetTarget(function(e,c) return c:IsOriginalCode(99980010,99980060,99980110,99980160,99980210,99980230,99980420) end)
 l:SetValue(function(e,c,sc) return 0x40000+c:GetLevel() end)
 l:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(l,tp)
end
