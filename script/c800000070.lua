--Grayshade the Phantom of Grayscale
Duel.LoadScript("grayscale-utility.lua")
local s,id=GetID()
local p=Grayscale
function s.initial_effect(c)
 c:EnableReviveLimit();Xyz.AddProcedure(c,nil,8,2,nil,nil,Xyz.InfiniteMats,nil,false,p.xyzgroup)
 local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,EFFECT_CANNOT_BE_LINK_MATERIAL,nil,nil,nil,EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE);e:SetValue(p.linklimit)
 p.effect(c,0,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,{id,0},CATEGORY_LEAVE_GRAVE,EFFECT_FLAG_CARD_TARGET,s.chcon,p.detach(1),s.chtg,s.chop)
 p.effect(c,1,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_PHASE|PHASE_END,LOCATION_MZONE,{id,1},CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET,nil,p.detach(2),s.thtg,s.thop)
end
s.listed_series={0x2410}
function s.chcon(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsSpellTrapEffect() end
function s.spell(c) return c:IsSpell() end
function s.chtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.spell(chkc) end
 -- Rewriting is legal even when the new resolution cannot perform its action.
 -- When a spell exists, establish its actual target on this response.
 if chk==0 then return true end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spell),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil)
 if #g>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
  Duel.SelectTarget(tp,aux.NecroValleyFilter(s.spell),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
 end
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetTargetCards(e):Filter(aux.NecroValleyFilter(Card.IsLocation),nil,LOCATION_GRAVE)
 local tc=g:GetFirst()
 Duel.ChangeTargetCard(ev,g)
 local fid=tc and tc:GetFieldID()
 Duel.ChangeChainOperation(ev,function(re,rp) s.rewrite(re,rp,tc,fid) end)
end
function s.rewrite(e,tp,tc,fid)
 local p1=1-tp
 if not tc or tc:GetFieldID()~=fid or not tc:IsLocation(LOCATION_GRAVE) or not tc:IsSpell() then return end
 if Duel.IsExistingMatchingCard(p.xyz,p1,LOCATION_MZONE,0,1,nil) and Duel.SelectYesNo(p1,aux.Stringid(id,2)) then
  Duel.Hint(HINT_SELECTMSG,p1,HINTMSG_XMATERIAL)
  local xc=Duel.SelectMatchingCard(p1,p.xyz,p1,LOCATION_MZONE,0,1,1,nil):GetFirst()
  if xc then Duel.Overlay(xc,tc) end
 end
end
function s.thfilter(c) return c:IsSetCard(p.SET) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.thfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.thop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) end
end
